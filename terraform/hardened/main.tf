resource "aws_kms_key" "data" {
  description         = "CMK for app data and EBS volumes"
  enable_key_rotation = true
}

resource "aws_iam_policy" "app_policy" {
  name        = "payment-api-secrets-reader"
  description = "Least-privilege read access to a single DB secret"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "ReadPaymentDbSecretOnly"
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = "arn:aws:secretsmanager:eu-west-2:123456789012:secret:prod/payment-api/db-*"
    }]
  })
}

resource "aws_s3_bucket" "app_data" {
  bucket = "asadyare-hardened-app-data"
}

resource "aws_s3_bucket_public_access_block" "app_data" {
  bucket                  = aws_s3_bucket.app_data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "app_data" {
  bucket = aws_s3_bucket.app_data.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.data.arn
    }
  }
}

resource "aws_s3_bucket_versioning" "app_data" {
  bucket = aws_s3_bucket.app_data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_security_group" "app_sg" {
  name        = "hardened-app-sg"
  description = "Private app tier security group"
  vpc_id      = "vpc-12345678"
}

resource "aws_security_group" "db_sg" {
  name        = "hardened-db-sg"
  description = "Allow Postgres only from private app tier"
  vpc_id      = "vpc-12345678"

  ingress {
    description     = "PostgreSQL from app tier only"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }

  egress {
    description = "Internal VPC traffic only"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }
}

resource "aws_ebs_volume" "app_disk" {
  availability_zone = "eu-west-2a"
  size              = 20
  encrypted         = true
  kms_key_id        = aws_kms_key.data.arn
}

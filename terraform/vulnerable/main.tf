resource "aws_iam_policy" "app_policy" {
  name        = "payment-api-vuln-policy"
  description = "Overly permissive wildcard policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "*"
      Resource = "*"
    }]
  })
}

resource "aws_s3_bucket" "app_data" {
  bucket = "asadyare-vuln-app-data"
}

resource "aws_security_group" "db_sg" {
  name        = "vuln-db-sg"
  description = "Open DB and SSH"
  vpc_id      = "vpc-12345678"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_ebs_volume" "app_disk" {
  availability_zone = "eu-west-2a"
  size              = 20
  encrypted         = false
}

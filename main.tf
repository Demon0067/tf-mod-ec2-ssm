provider "aws" {
  region = "ap-south-1"
}

# IAM Role for SSM
resource "aws_iam_role" "ssm_role" {
  name = "ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach SSM policy
resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance profile
resource "aws_iam_instance_profile" "profile" {
  name = "ec2-ssm-profile"
  role = aws_iam_role.ssm_role.name
}

# Security group (NO SSH)
resource "aws_security_group" "ec2_sg" {
  name   = "ec2-ssm-sg"
  vpc_id = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance using Terraform Registry module
module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.3.0"

  name = "dev-ec2"

  instance_type = "t3.micro"
  ami           = "ami-0f5ee92e2d63afc18"

  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  iam_instance_profile = aws_iam_instance_profile.profile.name

  root_block_device = {
  volume_size = 8
  volume_type = "gp3"
  }

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}
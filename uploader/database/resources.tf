provider "aws" {
  region = "us-east-1"
}

terraform {
  backend "s3" {
    bucket  = "terraformstate-vd2img"
    key     = "infra/prod/vd2img_uploader/db/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

resource "aws_security_group" "postgres_sg_vd2img_uploader" {
  name        = "postgres_sg_vd2img_uploader"
  description = "Security group for PostgreSQL database"
  tags        = var.uploader_tags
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

resource "aws_db_instance" "vd2img_uploader_db" {
  allocated_storage      = 20
  engine                 = "postgres"
  engine_version         = "17.5"
  instance_class         = "db.t3.micro"
  db_name                = var.uploader_db_name
  username               = var.uploader_db_user
  password               = var.uploader_db_password
  skip_final_snapshot    = true
  publicly_accessible    = true
  tags                   = var.uploader_tags
  vpc_security_group_ids = [aws_security_group.postgres_sg_vd2img_uploader.id]
}

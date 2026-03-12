provider "aws" {
  region = "us-east-1" 
}

terraform {
  backend "s3" {
    bucket  = "terraformstate-vd2img"
    key     = "infra/prod/vd2img_processor/sns/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

# Tópico SNS
resource "aws_sns_topic" "video_notifications" {
  name = "video-processing-topic"
}

# Assinatura de E-mail
resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.video_notifications.arn
  protocol  = "email"
  endpoint  = var.notification_email
}
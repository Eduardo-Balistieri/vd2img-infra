provider "aws" {
  region = "us-east-1" 
}

terraform {
  backend "s3" {
    bucket  = "terraformstate-vd2img"
    key     = "infra/prod/vd2img_uploader/sqs/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

# 1. Fila de Mensagens Mortas (DLQ) FIFO
resource "aws_sqs_queue" "video_dlq_fifo" {
  name                        = "video-processing-dlq.fifo"
  fifo_queue                  = true
  content_based_deduplication = true
}

# 2. Fila Principal FIFO
resource "aws_sqs_queue" "video_queue_fifo" {
  name                        = "video-processing-queue.fifo"
  fifo_queue                  = true
  content_based_deduplication = true
  visibility_timeout_seconds  = 600 
  receive_wait_time_seconds   = 20
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.video_dlq_fifo.arn
    maxReceiveCount     = 3
  })
}
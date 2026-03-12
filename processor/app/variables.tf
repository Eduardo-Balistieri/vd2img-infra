variable "dh_image" {
  description = "Docker Hub Image"
  default     = ""
}

variable "s3_bucket" {
  description = "S3 bucket name"
  default     = ""
}

variable "sqs_queue_url" {
  description = "SQS Queue URL"
  default     = ""
}

variable "postgres_url" { 
  description = "Postgres RDS URL"
  default     = "" 
}

variable "sns_topic_arn" {
  description = "SNS Topic ARN"
  default     = ""
}

variable "sqs_queue_name" {
  description = "SQS Queue Name"
  default     = ""
}

variable "aws_access_key_id" {
  description = "AWS Access Key ID"
  default     = ""
}

variable "aws_secret_access_key" {
  description = "AWS Secret Access Key"
  default     = ""
}

variable "aws_session_token" {
  description = "AWS Session Token"
  default     = ""
}

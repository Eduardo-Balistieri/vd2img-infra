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

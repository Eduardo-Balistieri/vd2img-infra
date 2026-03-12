variable "dh_image" {
  description = "Docker Hub Image"
  default     = ""
}

variable "postgres_url" { 
  description = "Postgres RDS URL"
  default     = "" 
}

variable "aws_region" {
  description = "AWS Region"
  default     = "us-east-1"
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

variable "s3_bucket_name" {
  description = "S3 bucket name"
  default     = ""
}

variable "sqs_queue_url" {
  description = "SQS Queue URL"
  default     = ""
}

variable "auth_service_url" {
  description = "Auth service URL"
  default     = ""
}

variable "auth_validate_endpoint" {
  description = "Auth service - validate endpoint"
  default     = "/auth/validate"
}

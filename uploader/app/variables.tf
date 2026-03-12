variable "dh_image" {
  description = "Docker Hub Image"
  default     = ""
}

variable "postgres_url" { 
  description = "Postgres RDS URL"
  default     = "" 
}

variable "aws_region" {
  default = "us-east-1"
}

variable "aws_access_key_id" {
  default = ""
}

variable "aws_secret_access_key" {
  default = ""
}

variable "aws_session_token" {
  default = ""
}

variable "s3_bucket_name" {
  default = ""
}

variable "sqs_queue_url" {
  default = ""
}

variable "auth_service_url" {
  default = ""
}

variable "auth_validate_endpoint" {
  default = "/auth/validate"
}

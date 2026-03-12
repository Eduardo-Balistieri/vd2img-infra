variable "dh_image" {
  description = "Docker Hub Image"
  default     = ""
}

variable "s3_bucket" {
  default = ""
}

variable "sqs_queue_url" {
  default = ""
}

variable "postgres_url" { 
  default = "" 
}

variable "sns_topic_arn" {
  default = ""
}

variable "sqs_queue_name" {
  default = ""
}

variable "dh_image" {
  description = "Docker Hub Image"
  default     = ""
}

variable "postgres_url" { 
  description = "Postgres RDS URL"
  default     = "" 
}

variable "jwt_secret" {
  description = "JWT Secret Key"
  default     = "" 
}

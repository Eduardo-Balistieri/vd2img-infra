variable "auth_db_user" {
  description = "Database user"
  default     = "postgres"
}

variable "auth_db_password" {
  description = "Database password"
  default     = ""
}

variable "auth_db_name" {
  description = "Database name"
  default     = "vd2img_auth"
}

variable "auth_tags" {
  default = {
    Name = "terraform-vd2img-auth"
  }
}
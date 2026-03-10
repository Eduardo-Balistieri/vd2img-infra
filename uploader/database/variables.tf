variable "uploader_db_user" {
  description = "Database user"
  default     = "postgres"
}

variable "uploader_db_password" {
  description = "Database password"
  default     = ""
}

variable "uploader_db_name" {
  description = "Database name"
  default     = "vd2img_uploader"
}

variable "uploader_tags" {
  default = {
    Name = "terraform-vd2img-uploader"
  }
}
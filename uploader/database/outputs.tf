output "endpoint_postgres" {
  description = "Postgres URL"
  value = aws_db_instance.vd2img_uploader_db.endpoint
}

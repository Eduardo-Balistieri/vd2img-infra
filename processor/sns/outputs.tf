output "sns_topic_arn" {
  description = "ARN do tópico SNS para notificações de processamento de vídeo"
  value = aws_sns_topic.video_notifications.arn
}

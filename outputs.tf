output "sns_topic_arn" {
  description = "The ARN of the SNS topic for scale alerts"
  value       = aws_sns_topic.scale_alert_topic.arn
}

output "cpu_alarm_arn" {
  description = "The ARN of the CloudWatch alarm for high CPU utilization"
  value       = aws_cloudwatch_metric_alarm.cpu_alarm_high.arn
}

output "scale_out_alarm_arn" {
  description = "The ARN of the CloudWatch alarm for scale-out events"
  value       = aws_cloudwatch_metric_alarm.scale_out_alarm.arn
}

output "secret_arn" {
  description = "The ARN of the created secret"
  value       = aws_secretsmanager_secret.example.arn
}

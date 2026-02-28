output "media_bucket_name" {
  value = aws_s3_bucket.media.id
}

output "media_bucket_arn" {
  value = aws_s3_bucket.media.arn
}

output "static_bucket_name" {
  value = aws_s3_bucket.static.id
}

output "logs_bucket_name" {
  value = aws_s3_bucket.logs.id
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.main.id
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.main.domain_name
}

output "cloudfront_arn" {
  value = aws_cloudfront_distribution.main.arn
}

output "notifications_queue_url" {
  value = aws_sqs_queue.notifications.url
}

output "notifications_queue_arn" {
  value = aws_sqs_queue.notifications.arn
}

output "media_processing_queue_url" {
  value = aws_sqs_queue.media_processing.url
}

output "media_processing_queue_arn" {
  value = aws_sqs_queue.media_processing.arn
}

output "sqs_queue_arns" {
  value = [
    aws_sqs_queue.notifications.arn,
    aws_sqs_queue.media_processing.arn,
  ]
}

output "sns_notifications_topic_arn" {
  value = aws_sns_topic.notifications.arn
}

# ============================================================
# Root Outputs
# ============================================================

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "Private application subnet IDs"
  value       = module.vpc.private_app_subnet_ids
}

output "private_data_subnet_ids" {
  description = "Private data subnet IDs"
  value       = module.vpc.private_data_subnet_ids
}

output "alb_dns_name" {
  description = "ALB DNS name — point your domain here if not using Route 53"
  value       = module.alb.alb_dns_name
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = module.s3_cloudfront.cloudfront_domain_name
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID (needed for cache invalidation)"
  value       = module.s3_cloudfront.cloudfront_distribution_id
}

output "rds_writer_endpoint" {
  description = "RDS Aurora writer endpoint"
  value       = module.rds.cluster_endpoint
  sensitive   = true
}

output "rds_reader_endpoint" {
  description = "RDS Aurora reader endpoint"
  value       = module.rds.cluster_reader_endpoint
  sensitive   = true
}

output "rds_proxy_endpoint" {
  description = "RDS Proxy endpoint (recommended for application use)"
  value       = module.rds.proxy_endpoint
  sensitive   = true
}

output "rds_secret_arn" {
  description = "ARN of the Secrets Manager secret containing DB credentials"
  value       = module.rds.secret_arn
}

output "redis_primary_endpoint" {
  description = "ElastiCache Redis primary endpoint"
  value       = module.elasticache.primary_endpoint
  sensitive   = true
}

output "media_bucket_name" {
  description = "S3 bucket for user media uploads"
  value       = module.s3_cloudfront.media_bucket_name
}

output "static_bucket_name" {
  description = "S3 bucket for static frontend assets"
  value       = module.s3_cloudfront.static_bucket_name
}

output "bastion_public_ip" {
  description = "Bastion host public IP for admin SSH access"
  value       = module.ec2_asg.bastion_public_ip
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.ec2_asg.asg_name
}

output "notifications_queue_url" {
  description = "SQS URL for notifications queue"
  value       = module.s3_cloudfront.notifications_queue_url
}

output "media_processing_queue_url" {
  description = "SQS URL for media processing queue"
  value       = module.s3_cloudfront.media_processing_queue_url
}

output "alert_topic_arn" {
  description = "SNS topic ARN for CloudWatch alerts"
  value       = module.monitoring.alert_topic_arn
}

output "cloudwatch_dashboard_url" {
  description = "URL to the CloudWatch dashboard"
  value       = "https://console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${module.monitoring.dashboard_name}"
}

output "deployment_summary" {
  description = "Key deployment information"
  value = {
    environment    = var.environment
    region         = var.aws_region
    app_url        = module.s3_cloudfront.cloudfront_domain_name
    alb_url        = module.alb.alb_dns_name
    asg_name       = module.ec2_asg.asg_name
    media_bucket   = module.s3_cloudfront.media_bucket_name
    static_bucket  = module.s3_cloudfront.static_bucket_name
  }
}

variable "project_name" { type = string }

variable "alert_emails" {
  description = "Email addresses to receive CloudWatch alarm notifications"
  type        = list(string)
  default     = []
}

variable "alb_arn_suffix" { type = string }
variable "target_group_arn_suffix" { type = string }
variable "asg_name" { type = string }
variable "rds_cluster_id" { type = string }
variable "redis_replication_group_id" { type = string }
variable "cloudfront_distribution_id" { type = string }
variable "notifications_dlq_name" { type = string }

variable "tags" {
  type    = map(string)
  default = {}
}

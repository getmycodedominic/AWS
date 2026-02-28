# ============================================================
# Root Variables
# ============================================================

# ── Project ───────────────────────────────────────────────────
variable "project_name" {
  description = "Short identifier for the project. Used as prefix for all resources."
  type        = string
  default     = "socialmedia"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,19}$", var.project_name))
    error_message = "project_name must be 3-20 lowercase alphanumeric characters or hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment: dev | staging | prod"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "owner" {
  description = "Team or person responsible for this infrastructure"
  type        = string
  default     = "platform-team"
}

variable "cost_center" {
  description = "Cost center for billing allocation"
  type        = string
  default     = "engineering"
}

# ── AWS ───────────────────────────────────────────────────────
variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

# ── Networking ────────────────────────────────────────────────
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of AZs to use (at least 2 recommended)"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "bastion_allowed_cidrs" {
  description = "CIDRs allowed to SSH to the bastion host"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}

# ── DNS / TLS ─────────────────────────────────────────────────
variable "domain_name" {
  description = "Root domain name (e.g. example.com). Leave empty to skip DNS/cert setup."
  type        = string
  default     = ""
}

variable "route53_zone_id" {
  description = "Route 53 hosted zone ID for the domain"
  type        = string
  default     = ""
}

variable "certificate_arn" {
  description = "ACM certificate ARN. Required if not using create_certificate."
  type        = string
  default     = ""
}

variable "create_certificate" {
  description = "Whether to create a new ACM certificate via DNS validation"
  type        = bool
  default     = false
}

variable "validate_certificate" {
  description = "Whether to validate the ACM certificate via Route 53"
  type        = bool
  default     = false
}

variable "create_dns_record" {
  description = "Whether to create Route 53 A records for the ALB"
  type        = bool
  default     = false
}

variable "waf_web_acl_arn" {
  description = "ARN of WAF Web ACL to attach to CloudFront (must be in us-east-1)"
  type        = string
  default     = ""
}

variable "cors_allowed_origins" {
  description = "Allowed origins for S3 CORS"
  type        = list(string)
  default     = ["*"]
}

variable "cloudfront_price_class" {
  description = "CloudFront price class: PriceClass_All | PriceClass_200 | PriceClass_100"
  type        = string
  default     = "PriceClass_200"
}

# ── EC2 / ASG ─────────────────────────────────────────────────
variable "ami_id" {
  description = "AMI ID for EC2 instances. Defaults to latest Amazon Linux 2023."
  type        = string
  default     = "ami-0c02fb55956c7d316" # Amazon Linux 2023, us-east-1 — update per region
}

variable "ec2_instance_type" {
  description = "EC2 instance type for the application tier"
  type        = string
  default     = "t3.medium"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 30
}

variable "ec2_public_key" {
  description = "SSH public key for EC2 key pair. Leave empty to skip."
  type        = string
  default     = ""
  sensitive   = true
}

variable "app_port" {
  description = "Port the application servers listen on"
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "ALB health check path"
  type        = string
  default     = "/health"
}

variable "asg_min_size" {
  description = "Minimum number of EC2 instances in the ASG"
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum number of EC2 instances in the ASG"
  type        = number
  default     = 10
}

variable "asg_desired_capacity" {
  description = "Desired number of EC2 instances"
  type        = number
  default     = 2
}

variable "enable_scheduled_scaling" {
  description = "Enable scheduled scale-down at night and scale-up in the morning"
  type        = bool
  default     = true
}

variable "create_bastion" {
  description = "Whether to create a bastion host for admin SSH access"
  type        = bool
  default     = true
}

# ── RDS ───────────────────────────────────────────────────────
variable "db_name" {
  description = "Database name"
  type        = string
  default     = "socialmedia"
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "dbadmin"
}

variable "rds_engine_version" {
  description = "Aurora PostgreSQL engine version"
  type        = string
  default     = "15.4"
}

variable "db_instance_class" {
  description = "RDS writer instance class"
  type        = string
  default     = "db.r6g.large"
}

variable "db_reader_instance_class" {
  description = "RDS reader instance class"
  type        = string
  default     = "db.r6g.large"
}

variable "create_rds_proxy" {
  description = "Create an RDS Proxy for connection pooling"
  type        = bool
  default     = true
}

# ── ElastiCache ───────────────────────────────────────────────
variable "redis_node_type" {
  description = "ElastiCache Redis node type"
  type        = string
  default     = "cache.r7g.large"
}

variable "redis_engine_version" {
  description = "ElastiCache Redis engine version"
  type        = string
  default     = "7.1"
}

# ── Monitoring ────────────────────────────────────────────────
variable "alert_emails" {
  description = "Email addresses to receive CloudWatch alarm notifications"
  type        = list(string)
  default     = []
}

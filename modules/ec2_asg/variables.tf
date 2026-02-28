variable "project_name" { type = string }
variable "aws_region" { type = string }
variable "environment" { type = string }

variable "ami_id" {
  description = "AMI ID for EC2 instances (Amazon Linux 2023 recommended)"
  type        = string
}

variable "instance_type" {
  type    = string
  default = "t3.medium"
}

variable "root_volume_size" {
  type    = number
  default = 30
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "public_key" {
  description = "SSH public key content for EC2 key pair"
  type        = string
  default     = ""
  sensitive   = true
}

variable "private_app_subnet_ids" {
  type = list(string)
}

variable "public_subnet_id" {
  description = "Public subnet for the bastion host"
  type        = string
}

variable "app_sg_id" { type = string }
variable "bastion_sg_id" { type = string }

variable "target_group_arns" {
  type = list(string)
}

variable "alb_arn_suffix" {
  type = string
}

variable "target_group_arn_suffix" {
  type = string
}

variable "asg_min_size" {
  type    = number
  default = 2
}

variable "asg_max_size" {
  type    = number
  default = 10
}

variable "asg_desired_capacity" {
  type    = number
  default = 2
}

variable "enable_scheduled_scaling" {
  type    = bool
  default = true
}

variable "create_bastion" {
  type    = bool
  default = true
}

variable "db_secret_arn" { type = string }
variable "redis_endpoint" { type = string }
variable "media_bucket_name" { type = string }
variable "sqs_queue_arns" {
  type    = list(string)
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}

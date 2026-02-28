variable "project_name" { type = string }
variable "vpc_id" { type = string }

variable "public_subnet_ids" {
  type = list(string)
}

variable "alb_public_sg_id" {
  type = string
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "api_port" {
  type    = number
  default = 8080
}

variable "health_check_path" {
  type    = string
  default = "/health"
}

variable "enable_deletion_protection" {
  type    = bool
  default = true
}

variable "enable_access_logs" {
  type    = bool
  default = true
}

variable "access_logs_bucket" {
  type    = string
  default = ""
}

variable "create_certificate" {
  type    = bool
  default = false
}

variable "validate_certificate" {
  type    = bool
  default = false
}

variable "existing_certificate_arn" {
  type    = string
  default = ""
}

variable "domain_name" {
  type    = string
  default = ""
}

variable "route53_zone_id" {
  type    = string
  default = ""
}

variable "create_dns_record" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}

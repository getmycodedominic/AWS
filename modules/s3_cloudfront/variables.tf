variable "project_name" { type = string }
variable "aws_account_id" { type = string }

variable "cors_allowed_origins" {
  type    = list(string)
  default = ["*"]
}

variable "alb_dns_name" { type = string }
variable "certificate_arn" {
  type    = string
  default = ""
}

variable "domain_name" {
  type    = string
  default = ""
}

variable "waf_web_acl_arn" {
  type    = string
  default = ""
}

variable "cloudfront_price_class" {
  description = "PriceClass_All | PriceClass_200 | PriceClass_100"
  type        = string
  default     = "PriceClass_200"
}

variable "tags" {
  type    = map(string)
  default = {}
}

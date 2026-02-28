# ============================================================
# terraform.tfvars — Development environment defaults
# Copy to terraform.prod.tfvars and adjust for production
# ============================================================

# ── Project ───────────────────────────────────────────────────
project_name = "socialmedia"
environment  = "dev"
owner        = "platform-team"
cost_center  = "engineering"

# ── AWS ───────────────────────────────────────────────────────
aws_region = "us-east-1"

# ── Networking ────────────────────────────────────────────────
vpc_cidr           = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]

# Restrict to your office/VPN IP in production
bastion_allowed_cidrs = ["10.0.0.0/8"]

# ── DNS / TLS ─────────────────────────────────────────────────
# Fill these in when you have a domain and ACM certificate
domain_name          = ""
route53_zone_id      = ""
certificate_arn      = ""
create_certificate   = false
validate_certificate = false
create_dns_record    = false
waf_web_acl_arn      = ""

cors_allowed_origins   = ["*"]
cloudfront_price_class = "PriceClass_200"

# ── EC2 / ASG ─────────────────────────────────────────────────
# Update ami_id to the latest Amazon Linux 2023 AMI for your region
ami_id           = "ami-0c02fb55956c7d316" # Amazon Linux 2023, us-east-1
ec2_instance_type = "t3.medium"
root_volume_size  = 30
ec2_public_key    = "" # Paste your SSH public key here

app_port          = 8080
health_check_path = "/health"

asg_min_size             = 2
asg_max_size             = 6
asg_desired_capacity     = 2
enable_scheduled_scaling = true
create_bastion           = true

# ── RDS ───────────────────────────────────────────────────────
db_name                  = "socialmedia"
db_username              = "dbadmin"
rds_engine_version       = "15.4"
db_instance_class        = "db.r6g.large"
db_reader_instance_class = "db.r6g.large"
create_rds_proxy         = true

# ── ElastiCache ───────────────────────────────────────────────
redis_node_type      = "cache.r7g.large"
redis_engine_version = "7.1"

# ── Monitoring ────────────────────────────────────────────────
alert_emails = [
  # "oncall@yourcompany.com",
  # "platform-team@yourcompany.com",
]

# ============================================================
# Root Module — Social Media Multi-Tier Architecture on AWS
# ============================================================
# Architecture:
#  [Users] → CloudFront CDN → [ALB] → [EC2 ASG (App Tier)]
#                                         ↓              ↓
#                                    Aurora PG       Redis
#                                   (Data Tier)    (Cache Tier)
#  Media/Static assets stored in S3, served via CloudFront
# ============================================================

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # Uncomment and configure for remote state
  # backend "s3" {
  #   bucket         = "your-terraform-state-bucket"
  #   key            = "social-media/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-state-lock"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
    CostCenter  = var.cost_center
  }
}

# ── Networking ────────────────────────────────────────────────
module "vpc" {
  source = "./modules/vpc"

  project_name       = var.project_name
  aws_region         = var.aws_region
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  enable_nat_gateway = true
  single_nat_gateway = var.environment == "dev" ? true : false
  enable_flow_logs   = true
  tags               = local.common_tags
}

# ── Security Groups ───────────────────────────────────────────
module "security_groups" {
  source = "./modules/security_groups"

  project_name          = var.project_name
  vpc_id                = module.vpc.vpc_id
  app_port              = var.app_port
  bastion_allowed_cidrs = var.bastion_allowed_cidrs
  tags                  = local.common_tags
}

# ── S3, CloudFront, SQS, SNS ──────────────────────────────────
module "s3_cloudfront" {
  source = "./modules/s3_cloudfront"

  project_name           = var.project_name
  aws_account_id         = data.aws_caller_identity.current.account_id
  cors_allowed_origins   = var.cors_allowed_origins
  alb_dns_name           = module.alb.alb_dns_name
  certificate_arn        = var.certificate_arn
  domain_name            = var.domain_name
  waf_web_acl_arn        = var.waf_web_acl_arn
  cloudfront_price_class = var.cloudfront_price_class
  tags                   = local.common_tags
}

# ── Application Load Balancer ─────────────────────────────────
module "alb" {
  source = "./modules/alb"

  project_name               = var.project_name
  vpc_id                     = module.vpc.vpc_id
  public_subnet_ids          = module.vpc.public_subnet_ids
  alb_public_sg_id           = module.security_groups.alb_public_sg_id
  app_port                   = var.app_port
  api_port                   = var.app_port
  health_check_path          = var.health_check_path
  enable_deletion_protection = var.environment == "prod" ? true : false
  enable_access_logs         = true
  access_logs_bucket         = module.s3_cloudfront.logs_bucket_name
  create_certificate         = var.create_certificate
  validate_certificate       = var.validate_certificate
  existing_certificate_arn   = var.certificate_arn
  domain_name                = var.domain_name
  route53_zone_id            = var.route53_zone_id
  create_dns_record          = var.create_dns_record
  tags                       = local.common_tags

  depends_on = [module.s3_cloudfront]
}

# ── RDS Aurora PostgreSQL ─────────────────────────────────────
module "rds" {
  source = "./modules/rds"

  project_name             = var.project_name
  private_data_subnet_ids  = module.vpc.private_data_subnet_ids
  rds_sg_id                = module.security_groups.rds_sg_id
  db_name                  = var.db_name
  db_username              = var.db_username
  engine_version           = var.rds_engine_version
  db_instance_class        = var.db_instance_class
  db_reader_instance_class = var.db_reader_instance_class
  reader_instance_count    = var.environment == "prod" ? 2 : 1
  backup_retention_days    = var.environment == "prod" ? 14 : 3
  deletion_protection      = var.environment == "prod" ? true : false
  skip_final_snapshot      = var.environment == "prod" ? false : true
  apply_immediately        = var.environment != "prod"
  create_rds_proxy         = var.create_rds_proxy
  tags                     = local.common_tags
}

# ── ElastiCache Redis ─────────────────────────────────────────
module "elasticache" {
  source = "./modules/elasticache"

  project_name            = var.project_name
  private_data_subnet_ids = module.vpc.private_data_subnet_ids
  elasticache_sg_id       = module.security_groups.elasticache_sg_id
  node_type               = var.redis_node_type
  num_cache_nodes         = var.environment == "prod" ? 2 : 1
  engine_version          = var.redis_engine_version
  snapshot_retention_days = var.environment == "prod" ? 5 : 1
  apply_immediately       = var.environment != "prod"
  tags                    = local.common_tags
}

# ── EC2 Auto Scaling Group ────────────────────────────────────
module "ec2_asg" {
  source = "./modules/ec2_asg"

  project_name             = var.project_name
  aws_region               = var.aws_region
  environment              = var.environment
  ami_id                   = var.ami_id
  instance_type            = var.ec2_instance_type
  root_volume_size         = var.root_volume_size
  app_port                 = var.app_port
  public_key               = var.ec2_public_key
  private_app_subnet_ids   = module.vpc.private_app_subnet_ids
  public_subnet_id         = module.vpc.public_subnet_ids[0]
  app_sg_id                = module.security_groups.app_sg_id
  bastion_sg_id            = module.security_groups.bastion_sg_id
  target_group_arns        = [module.alb.app_target_group_arn, module.alb.api_target_group_arn]
  alb_arn_suffix           = module.alb.alb_arn
  target_group_arn_suffix  = module.alb.app_target_group_arn
  asg_min_size             = var.asg_min_size
  asg_max_size             = var.asg_max_size
  asg_desired_capacity     = var.asg_desired_capacity
  enable_scheduled_scaling = var.enable_scheduled_scaling
  create_bastion           = var.create_bastion
  db_secret_arn            = module.rds.secret_arn
  redis_endpoint           = module.elasticache.primary_endpoint
  media_bucket_name        = module.s3_cloudfront.media_bucket_name
  sqs_queue_arns           = module.s3_cloudfront.sqs_queue_arns
  tags                     = local.common_tags

  depends_on = [module.rds, module.elasticache]
}

# ── Monitoring & Alerting ─────────────────────────────────────
module "monitoring" {
  source = "./modules/monitoring"

  project_name               = var.project_name
  alert_emails               = var.alert_emails
  alb_arn_suffix             = module.alb.alb_arn
  target_group_arn_suffix    = module.alb.app_target_group_arn
  asg_name                   = module.ec2_asg.asg_name
  rds_cluster_id             = module.rds.cluster_identifier
  redis_replication_group_id = module.elasticache.replication_group_id
  cloudfront_distribution_id = module.s3_cloudfront.cloudfront_distribution_id
  notifications_dlq_name     = "${var.project_name}-notifications-dlq"
  tags                       = local.common_tags

  depends_on = [module.alb, module.ec2_asg, module.rds, module.elasticache, module.s3_cloudfront]
}

# ============================================================
# ElastiCache Redis Module (Caching / Sessions / Pub-Sub)
# ============================================================

# ── Subnet Group ─────────────────────────────────────────────
resource "aws_elasticache_subnet_group" "main" {
  name        = "${var.project_name}-redis-subnet-group"
  description = "Redis subnet group for ${var.project_name}"
  subnet_ids  = var.private_data_subnet_ids

  tags = var.tags
}

# ── Parameter Group ───────────────────────────────────────────
resource "aws_elasticache_parameter_group" "main" {
  name   = "${var.project_name}-redis-params"
  family = "redis7"

  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru"
  }

  parameter {
    name  = "timeout"
    value = "300"
  }

  parameter {
    name  = "tcp-keepalive"
    value = "300"
  }

  # Enable keyspace notifications for pub/sub (social media feeds, notifications)
  parameter {
    name  = "notify-keyspace-events"
    value = "Ex" # Expired events
  }

  tags = var.tags
}

# ── KMS Key for Redis at-rest encryption ──────────────────────
resource "aws_kms_key" "redis" {
  description             = "KMS key for ${var.project_name} ElastiCache Redis"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(var.tags, { Name = "${var.project_name}-redis-kms" })
}

resource "aws_kms_alias" "redis" {
  name          = "alias/${var.project_name}-redis"
  target_key_id = aws_kms_key.redis.key_id
}

# ── ElastiCache Replication Group (Redis Cluster) ─────────────
resource "aws_elasticache_replication_group" "main" {
  replication_group_id = "${var.project_name}-redis"
  description          = "Redis cluster for ${var.project_name} - sessions, caching, pub/sub"

  node_type            = var.node_type
  num_cache_clusters   = var.num_cache_nodes
  parameter_group_name = aws_elasticache_parameter_group.main.name
  subnet_group_name    = aws_elasticache_subnet_group.main.name
  security_group_ids   = [var.elasticache_sg_id]

  engine               = "redis"
  engine_version       = var.engine_version
  port                 = 6379

  # High Availability
  automatic_failover_enabled = var.num_cache_nodes > 1 ? true : false
  multi_az_enabled           = var.num_cache_nodes > 1 ? true : false

  # Security
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  kms_key_id                 = aws_kms_key.redis.arn
  auth_token                 = random_password.redis_auth.result
  auth_token_update_strategy = "ROTATE"

  # Maintenance
  maintenance_window       = "sun:05:00-sun:06:00"
  snapshot_window          = "03:00-04:00"
  snapshot_retention_limit = var.snapshot_retention_days

  apply_immediately = var.apply_immediately

  log_delivery_configuration {
    destination      = aws_cloudwatch_log_group.redis_slow.name
    destination_type = "cloudwatch-logs"
    log_format       = "text"
    log_type         = "slow-log"
  }

  log_delivery_configuration {
    destination      = aws_cloudwatch_log_group.redis_engine.name
    destination_type = "cloudwatch-logs"
    log_format       = "json"
    log_type         = "engine-log"
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-redis"
    Tier = "cache"
  })
}

# ── CloudWatch Log Groups for Redis ──────────────────────────
resource "aws_cloudwatch_log_group" "redis_slow" {
  name              = "/aws/elasticache/${var.project_name}/slow-logs"
  retention_in_days = 14
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "redis_engine" {
  name              = "/aws/elasticache/${var.project_name}/engine-logs"
  retention_in_days = 14
  tags              = var.tags
}

# ── Redis Auth Token (stored in Secrets Manager) ──────────────
resource "random_password" "redis_auth" {
  length  = 32
  special = false # Redis auth token cannot contain special chars
}

resource "aws_secretsmanager_secret" "redis_auth" {
  name                    = "${var.project_name}/redis/auth-token"
  description             = "Redis AUTH token for ${var.project_name}"
  recovery_window_in_days = 7
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "redis_auth" {
  secret_id = aws_secretsmanager_secret.redis_auth.id
  secret_string = jsonencode({
    auth_token = random_password.redis_auth.result
    endpoint   = aws_elasticache_replication_group.main.primary_endpoint_address
    port       = 6379
  })
}

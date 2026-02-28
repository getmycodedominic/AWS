# ============================================================
# RDS Aurora PostgreSQL Module (Data Tier)
# ============================================================

# ── Subnet Group ─────────────────────────────────────────────
resource "aws_db_subnet_group" "main" {
  name        = "${var.project_name}-db-subnet-group"
  description = "Subnet group for ${var.project_name} RDS"
  subnet_ids  = var.private_data_subnet_ids

  tags = merge(var.tags, { Name = "${var.project_name}-db-subnet-group" })
}

# ── Parameter Group ───────────────────────────────────────────
resource "aws_rds_cluster_parameter_group" "main" {
  name        = "${var.project_name}-aurora-pg-params"
  family      = "aurora-postgresql15"
  description = "Aurora PostgreSQL parameters for ${var.project_name}"

  parameter {
    name  = "log_connections"
    value = "1"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  parameter {
    name  = "log_lock_waits"
    value = "1"
  }

  parameter {
    name  = "log_min_duration_statement"
    value = "1000" # Log queries slower than 1s
  }

  parameter {
    name  = "shared_preload_libraries"
    value = "pg_stat_statements"
  }

  parameter {
    name  = "pg_stat_statements.track"
    value = "ALL"
  }

  tags = var.tags
}

resource "aws_db_parameter_group" "main" {
  name   = "${var.project_name}-aurora-pg-instance-params"
  family = "aurora-postgresql15"

  tags = var.tags
}

# ── Random password for RDS (stored in Secrets Manager) ───────
resource "random_password" "db" {
  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.project_name}/rds/credentials"
  description             = "RDS credentials for ${var.project_name}"
  recovery_window_in_days = 7

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db.result
    host     = aws_rds_cluster.main.endpoint
    port     = aws_rds_cluster.main.port
    dbname   = var.db_name
    engine   = "aurora-postgresql"
  })
}

# ── KMS Key for RDS encryption ────────────────────────────────
resource "aws_kms_key" "rds" {
  description             = "KMS key for ${var.project_name} RDS encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(var.tags, { Name = "${var.project_name}-rds-kms" })
}

resource "aws_kms_alias" "rds" {
  name          = "alias/${var.project_name}-rds"
  target_key_id = aws_kms_key.rds.key_id
}

# ── Aurora PostgreSQL Cluster ─────────────────────────────────
resource "aws_rds_cluster" "main" {
  cluster_identifier              = "${var.project_name}-aurora-cluster"
  engine                          = "aurora-postgresql"
  engine_version                  = var.engine_version
  database_name                   = var.db_name
  master_username                 = var.db_username
  master_password                 = random_password.db.result
  db_subnet_group_name            = aws_db_subnet_group.main.name
  vpc_security_group_ids          = [var.rds_sg_id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.main.name

  # Encryption
  storage_encrypted = true
  kms_key_id        = aws_kms_key.rds.arn

  # Backup
  backup_retention_period      = var.backup_retention_days
  preferred_backup_window      = "02:00-03:00"
  preferred_maintenance_window = "sun:04:00-sun:05:00"
  copy_tags_to_snapshot        = true
  deletion_protection          = var.deletion_protection
  skip_final_snapshot          = var.skip_final_snapshot
  final_snapshot_identifier    = var.skip_final_snapshot ? null : "${var.project_name}-final-snapshot"

  # Logging
  enabled_cloudwatch_logs_exports = ["postgresql"]

  # Advanced features
  enable_http_endpoint = false # Aurora Serverless Data API (disabled for provisioned)

  apply_immediately = var.apply_immediately

  tags = merge(var.tags, {
    Name = "${var.project_name}-aurora-cluster"
    Tier = "data"
  })

  lifecycle {
    ignore_changes = [master_password]
  }
}

# ── Aurora Cluster Instances ──────────────────────────────────
resource "aws_rds_cluster_instance" "writer" {
  identifier              = "${var.project_name}-aurora-writer"
  cluster_identifier      = aws_rds_cluster.main.id
  instance_class          = var.db_instance_class
  engine                  = aws_rds_cluster.main.engine
  engine_version          = aws_rds_cluster.main.engine_version
  db_parameter_group_name = aws_db_parameter_group.main.name
  db_subnet_group_name    = aws_db_subnet_group.main.name

  performance_insights_enabled          = true
  performance_insights_retention_period = 7
  monitoring_interval                   = 60
  monitoring_role_arn                   = aws_iam_role.rds_enhanced_monitoring.arn

  apply_immediately   = var.apply_immediately
  publicly_accessible = false

  tags = merge(var.tags, {
    Name = "${var.project_name}-aurora-writer"
    Role = "writer"
  })
}

resource "aws_rds_cluster_instance" "reader" {
  count = var.reader_instance_count

  identifier              = "${var.project_name}-aurora-reader-${count.index + 1}"
  cluster_identifier      = aws_rds_cluster.main.id
  instance_class          = var.db_reader_instance_class
  engine                  = aws_rds_cluster.main.engine
  engine_version          = aws_rds_cluster.main.engine_version
  db_parameter_group_name = aws_db_parameter_group.main.name
  db_subnet_group_name    = aws_db_subnet_group.main.name

  performance_insights_enabled          = true
  performance_insights_retention_period = 7
  monitoring_interval                   = 60
  monitoring_role_arn                   = aws_iam_role.rds_enhanced_monitoring.arn

  apply_immediately   = var.apply_immediately
  publicly_accessible = false

  tags = merge(var.tags, {
    Name = "${var.project_name}-aurora-reader-${count.index + 1}"
    Role = "reader"
  })
}

# ── Enhanced Monitoring IAM Role ──────────────────────────────
resource "aws_iam_role" "rds_enhanced_monitoring" {
  name = "${var.project_name}-rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "monitoring.rds.amazonaws.com" }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "rds_enhanced_monitoring" {
  role       = aws_iam_role.rds_enhanced_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# ── RDS Proxy (connection pooling for social media workloads) ─
resource "aws_db_proxy" "main" {
  count = var.create_rds_proxy ? 1 : 0

  name                   = "${var.project_name}-rds-proxy"
  debug_logging          = false
  engine_family          = "POSTGRESQL"
  idle_client_timeout    = 1800
  require_tls            = true
  role_arn               = aws_iam_role.rds_proxy[0].arn
  vpc_security_group_ids = [var.rds_sg_id]
  vpc_subnet_ids         = var.private_data_subnet_ids

  auth {
    auth_scheme = "SECRETS"
    iam_auth    = "DISABLED"
    secret_arn  = aws_secretsmanager_secret.db.arn
  }

  tags = merge(var.tags, { Name = "${var.project_name}-rds-proxy" })
}

resource "aws_db_proxy_default_target_group" "main" {
  count         = var.create_rds_proxy ? 1 : 0
  db_proxy_name = aws_db_proxy.main[0].name

  connection_pool_config {
    connection_borrow_timeout    = 120
    max_connections_percent      = 100
    max_idle_connections_percent = 50
  }
}

resource "aws_db_proxy_target" "main" {
  count                 = var.create_rds_proxy ? 1 : 0
  db_cluster_identifier = aws_rds_cluster.main.cluster_identifier
  db_proxy_name         = aws_db_proxy.main[0].name
  target_group_name     = aws_db_proxy_default_target_group.main[0].name
}

resource "aws_iam_role" "rds_proxy" {
  count = var.create_rds_proxy ? 1 : 0
  name  = "${var.project_name}-rds-proxy-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "rds.amazonaws.com" }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "rds_proxy" {
  count = var.create_rds_proxy ? 1 : 0
  name  = "${var.project_name}-rds-proxy-policy"
  role  = aws_iam_role.rds_proxy[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = aws_secretsmanager_secret.db.arn
    }]
  })
}

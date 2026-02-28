output "cluster_endpoint" {
  description = "Writer endpoint"
  value       = aws_rds_cluster.main.endpoint
}

output "cluster_reader_endpoint" {
  description = "Reader endpoint"
  value       = aws_rds_cluster.main.reader_endpoint
}

output "proxy_endpoint" {
  description = "RDS Proxy endpoint (use this in app)"
  value       = var.create_rds_proxy ? aws_db_proxy.main[0].endpoint : aws_rds_cluster.main.endpoint
}

output "cluster_port" {
  value = aws_rds_cluster.main.port
}

output "db_name" {
  value = aws_rds_cluster.main.database_name
}

output "secret_arn" {
  description = "ARN of the Secrets Manager secret containing DB credentials"
  value       = aws_secretsmanager_secret.db.arn
}

output "cluster_identifier" {
  value = aws_rds_cluster.main.cluster_identifier
}

output "kms_key_arn" {
  value = aws_kms_key.rds.arn
}

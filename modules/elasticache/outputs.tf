output "primary_endpoint" {
  value = aws_elasticache_replication_group.main.primary_endpoint_address
}

output "reader_endpoint" {
  value = aws_elasticache_replication_group.main.reader_endpoint_address
}

output "port" {
  value = 6379
}

output "auth_secret_arn" {
  value = aws_secretsmanager_secret.redis_auth.arn
}

output "replication_group_id" {
  value = aws_elasticache_replication_group.main.id
}

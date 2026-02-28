output "alb_public_sg_id" {
  value = aws_security_group.alb_public.id
}

output "alb_internal_sg_id" {
  value = aws_security_group.alb_internal.id
}

output "app_sg_id" {
  value = aws_security_group.app.id
}

output "rds_sg_id" {
  value = aws_security_group.rds.id
}

output "elasticache_sg_id" {
  value = aws_security_group.elasticache.id
}

output "bastion_sg_id" {
  value = aws_security_group.bastion.id
}

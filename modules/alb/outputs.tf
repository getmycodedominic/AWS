output "alb_arn" {
  value = aws_lb.public.arn
}

output "alb_dns_name" {
  value = aws_lb.public.dns_name
}

output "alb_zone_id" {
  value = aws_lb.public.zone_id
}

output "https_listener_arn" {
  value = aws_lb_listener.https.arn
}

output "app_target_group_arn" {
  value = aws_lb_target_group.app.arn
}

output "api_target_group_arn" {
  value = aws_lb_target_group.api.arn
}

output "certificate_arn" {
  value = var.create_certificate ? aws_acm_certificate.main[0].arn : var.existing_certificate_arn
}

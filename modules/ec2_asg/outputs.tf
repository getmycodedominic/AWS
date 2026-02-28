output "asg_name" {
  value = aws_autoscaling_group.app.name
}

output "asg_arn" {
  value = aws_autoscaling_group.app.arn
}

output "launch_template_id" {
  value = aws_launch_template.app.id
}

output "app_iam_role_arn" {
  value = aws_iam_role.app.arn
}

output "bastion_public_ip" {
  value = var.create_bastion ? aws_eip.bastion[0].public_ip : null
}

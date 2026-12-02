output "web_public_ip" {
  description = "Public IPv4 address of abs-lab-web-001"
  value       = aws_instance.web.public_ip
}

output "application_url" {
  description = "Live HTTP URL for the leaderboard frontend"
  value       = "http://${aws_instance.web.public_ip}"
}

output "health_check_url" {
  description = "API health check endpoint"
  value       = "http://${aws_instance.web.public_ip}/api/health"
}

output "rds_private_endpoint" {
  description = "Private DNS endpoint of abs-lab-db-001"
  value       = aws_db_instance.mysql.address
}

output "ssm_connect_command" {
  description = "Connect to abs-lab-web-001 without SSH keys via SSM Session Manager"
  value       = "aws ssm start-session --target ${aws_instance.web.id} --region ${var.aws_region}"
}

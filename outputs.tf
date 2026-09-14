output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

output "load_balancer_dns" {
  description = "DNS name of the web tier's load balancer"
  value       = aws_lb.web.dns_name
}

output "app_instance_ids" {
  description = "IDs of the app tier EC2 instances"
  value       = [aws_instance.app_a.id, aws_instance.app_b.id]
}

output "database_endpoint" {
  description = "Connection endpoint for the RDS database"
  value       = aws_db_instance.main.endpoint
}

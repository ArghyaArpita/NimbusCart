data "aws_eip" "nat" {
  id = "YOUR_EIP_ALLOCATION_ID"
}

output "web_public_ip" {
  description = "Public IP address of the Web tier"
  value       = aws_instance.web.public_ip
}

output "app_private_ip" {
  description = "Private IP address of the App tier"
  value       = aws_instance.app.private_ip
}

output "db_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = aws_db_instance.nimbuscart.endpoint
}

output "peering_connection_id" {
  description = "VPC peering connection ID"
  value       = aws_vpc_peering_connection.web_to_data.id
}

output "nat_gateway_public_ip" {
  description = "Public IP address of the NAT Gateway"
  value       = data.aws_eip.nat.public_ip
}

output "frontend_url" {
  description = "URL to access the frontend"
  value       = "http://${aws_instance.web.public_ip}"
}

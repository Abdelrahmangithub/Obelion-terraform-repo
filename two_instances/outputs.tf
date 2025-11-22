output "instance_ip_addresses" {
  description = "Instance IP address"
  value = aws_instance.oneone[*].public_ip #showing all instance IPs
}   
output "instance_ids" {
  description = "Instance IDs"
  value = aws_instance.oneone[*].id #showing all instance IDs
}    
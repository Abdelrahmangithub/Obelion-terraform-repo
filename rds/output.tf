#enable output of RDS endpoint and port to connect to the backend instances
output "mysql_endpoint" {
  value = aws_db_instance.mysql.address
}

output "mysql_port" {
  value = aws_db_instance.mysql.port
}

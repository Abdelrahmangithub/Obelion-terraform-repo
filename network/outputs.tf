#-------------------------------------------------------------------
# Outputs

# Output the VPC ID
output "vpc_id" {
    value = aws_vpc.main.id
}

# Output the Subnet IDs
output "subnets" {   
    value = [aws_subnet.subnet1.id, aws_subnet.subnet2.id]
}   

output "private_subnets" {
    value = [aws_subnet.rds_private1.id, aws_subnet.rds_private2.id]
}
######################################################################
output "subnet1a_id" {   
    value = aws_subnet.subnet1.id
}
output "subnet1b_id" {   
    value = aws_subnet.subnet2.id
} 
output "rds_private1_id" {   
    value = aws_subnet.rds_private1.id
}
output "rds_private2_id" {   
    value = aws_subnet.rds_private2.id
}  
######################################################################

# Output the Security Group ID
output "backend_sg" {
    value = aws_security_group.backend_sg.id
}
output "instances_sg" {
    value = [aws_security_group.frontend_sg.id, aws_security_group.backend_sg.id]
}

#-------------------------------------------------------------------
# Output the Internet Gateway ID
#output "internet_gateway_id" {      
 #   value = aws_internet_gateway.igw.id
#}

# Output the Route Table ID
#output "route_table_id" {     
 #   value = aws_route_table.rt.id
#}       

# Output the Route IDs
#output "route_ids" {        
 #   value = [aws_route.route.id]
#}   

# Output the Route Table Association IDs
#output "route_table_association_ids" {        
 #   value   = [aws_route_table_association.a.id, aws_route_table_association.b.id]
#}    

# Output the Security Group ARN
#output "security_group1_arn" {    
 #   value = aws_security_group.alb_sg.arn
#}  
#output "security_group2_arn" {    
 #   value = aws_security_group.asg_sg.arn
#}     
# Output the Security Group Name
#output "security_group1_name" {    
 #   value = aws_security_group.asg_sg.name
#}   
#output "security_group2_name" {    
 #   value = aws_security_group.alb_sg.name
#}
resource "aws_instance" "oneone" {
  count = 2
  ami           = "ami-01fd6fa49060e89a6" # Amazon Ubuntu 22.04 (eu-north-1)
  instance_type = "t3.micro"
  # Use element if you have just a few subnets and you made them manually
  #subnet_id     = element([aws_subnet.subnet1.id, aws_subnet.subnet2.id], count.index)
  subnet_id = var.subnets[count.index] # Added subnet as a string
  vpc_security_group_ids = [var.instances_sg[count.index]] # Added security group as a list
  
  # Verify that you have a key pair created in the region you are working on
  key_name = "key1" # my key pair name
  associate_public_ip_address = true # to assign public IP
  
  # it will be like this
  # subnet_id = "subnet-xyz"
  # vpc_security_group_ids = ["sg-123"]

  # the folowing user_data will install and configure CloudWatch agent to send CPU and Memory metrics to CloudWatch
  user_data = <<-EOF
#!/bin/bash
sudo apt update -y
sudo apt install -y wget
wget https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
sudo dpkg -i amazon-cloudwatch-agent.deb

# Create CloudWatch agent configuration file
cat <<'EOC' > /home/ubuntu/cw-config.json
{
  "metrics": {
    "append_dimensions": {
      "InstanceId": "$${aws:InstanceId}"      # Note: I Use double $$ to escape in heredoc
    },
    "metrics_collected": {
      "cpu": {
        "measurement": ["usage_idle","usage_system"], # CPU metrics to collect
        "metrics_collection_interval": 60             # in seconds
      },
      "mem": {
        "measurement": ["mem_used_percent"],          # Memory metrics to collect
        "metrics_collection_interval": 60             # in seconds
      }
    }
  }
}
EOC
sudo systemctl enable amazon-cloudwatch-agent
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -c file:/home/ubuntu/cw-config.json -s
EOF

  # Add tags to identify instances with count index and conditional expression
  tags = {
    Name = count.index == 0 ? "Frontend_Instance_TF" : "Backend_Instance_TF"
  }
  # tags = {
  #   Name = "First_Instance_TF_${count.index}"
  # }
  #depends_on = [ aws_dynamodb_table.terraform_locks, aws_s3_bucket.terraform_state ]
  
}
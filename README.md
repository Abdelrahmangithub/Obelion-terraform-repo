# IaC

## Overview

This Project contains the materials and solution for **Iac using Terraform** and this project focuses on applying all concepts of terraform as Iac.

## Contents

- `backend` — backend module
- `rds` — RDS module
- `cloudwatch_and_SNS` — cloudwatch_and_SNS module
- `network` — network module
- `screenshots` — Results
- `two_instance` — two_instances module
- `main.tf` — Root module
- `outputs.tf` — outputs of root module
- `provider.tf` — provider of root module
- `Important.txt` — Important Summary
- `testSNS.txt` — Text file to test SNS
- `README.md` — Assignment documentation
- `Azure Migration` — My Plan to migrate to cloud 

## Requirements
- AWS accounnt
- WSL
- Terraform


## First of all

Create a User and put it in a group 
Attach IAM Policies to this User
IAm policies:

![IAM](image.png)

configure This user to your WSL.

## Pre information

If you will use modules so each module should have three files
- main.tf      ==> contains all resources
- variables.tf ==> contains the variables may be from another module and you need it.
- outputs.tf   ==> contains the outputs of this module and may be used by another module.

## Setup of the backend 

In this module I made S3 bucket also dynamoDB table to just avoid conflict if more than one work on the infrastructure as I save the state file there and I made locked to edit it from more than one at the same time. 

Also I enabled versioning to enable us to restore the data if error ocured as we will have all versions.

The provider is aws.

This module you run it once at first of the structure and don't call it at the root module.

After the backend setup you will see:
1) S3 bucket:

![My bucket](<S3 bucket.png>)

2) dynamoDB table

![My Table](<DynamoDB table.png>)


## Setup of the network

In this module I made:
- VPC
- public subnet in eu-north-1a AZ.
- public subnet in eu-north-1b AZ.
- private subnet in eu-north-1a AZ.
- private subnet in eu-north-1b AZ.
- Routing Table for subnet1.
- Routing Table for subnet2. 
- Internet Gateway (IGW).
- Security Group for backend.
- Security Group for frontend.

This module give me all the network outlines and where to put the instances.
This module output should have VPC_id, subnets_id and SGs_id.

Run it Using:
```bash
terraform init -reconfigure
terraform plan
terraform apply
```

After runnig all the project you will see: 

1) VPC & Subnets

![Map1](<Resources map.png>)

![Map2](<Resource map 2.png>)


## setup of two_instance

In this module I made one EC2 instance in each subnet its os is ubuntu and type of t3.micro

Variables of This module take the outputs of the network module.

outputs of this module is The instances IP.

The o/p is :

![EC2 Instances](<final instances.png>)


## setup of RDS

In this module I focused to make RDS (DB Instance) for mysql database 
This instance connected to laravel backend Instance.
Type of this instance is db.t4g.micro and size is 20 gb.
We need its endPoint to connect it to backend

After runnig all the project you will see: 

1) RDS 
![RDS](rds2.png)

## setup of cloudwatch_and_SNS

In this module I made an Eventbridge (cloudwatch) resource and connected it to SNS resource and its Job to send me an email if ASG Terminate/Launch Events.

You can stress the server and get an email If not then apply this in the server:
```bash
     wget https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
     sudo dpkg -i amazon-cloudwatch-agent.deb
     systemctl status amazon-cloudwatch-agent
     sudo systemctl start amazon-cloudwatch-agent
     sudo systemctl enable amazon-cloudwatch-agent
     vi cw-config.json #put the file i will write after that
     sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl     -a fetch-config -m ec2 -c file:/home/ubuntu/cw-config.json -s
     systemctl status amazon-cloudwatch-agent
     stress --cpu 2 --timeout 90
```

and cw-config.json to collect metrics of CPU and mimory
```json
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "cwagent"
  },
  "metrics": {
    "append_dimensions": {
      "InstanceId": "${aws:InstanceId}"
    },
    "metrics_collected": {
      "cpu": {
        "measurement": [
          "cpu_usage_idle",
          "cpu_usage_iowait",
          "cpu_usage_user",
          "cpu_usage_system"
        ],
        "metrics_collection_interval": 60,
        "totalcpu": true
      },
      "mem": {
        "measurement": [
          "mem_used_percent"
        ],
        "metrics_collection_interval": 60
      },
      "disk": {
        "measurement": [
          "used_percent"
        ],
        "metrics_collection_interval": 60,
        "resources": [
          "/"
        ]
      }
    }
  }
}
```

After runnig all the project you will see:

1) SNS Topic

![SNS](<SNS topic.png>)


2) cloudWatch

![CloudWatch](<Screenshot 2025-11-22 190036.png>)


3) recieved emails

![Emails](<Alarm Notification in Gmail.png>)


You can test this module by:

```bash
aws sns publish \
  --region eu-north-1 \
  --topic-arn arn:aws:sns:eu-north-1:715227882478:asg-events-topic \
  --message "Test message from Terraform"
```

It will send you an email and its content:

![Test](<Test Message.png>)


## setup of root module

- main.tf contains all module and the variables that I will give them to each module.

- provide.tf contains my provider and its backend.

- outputs.tf contains outputs of all project.

Run it Using:
```bash
terraform init -reconfigure
terraform plan
terraform apply
```


## Final stage And full infra
The final output you will get:

![Full Infra](image-1.png)


## Author

- [Abdelrahman Ayman]
- [abdelrahmanayman000@gmail.com]

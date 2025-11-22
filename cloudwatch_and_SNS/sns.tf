# SNS Topic
resource "aws_sns_topic" "cpu_alerts" {
  name = var.sns_topic_name # comes from variables.tf file
}

# SNS Subscription (email)
resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.cpu_alerts.arn  # reference to the SNS topic
  protocol  = "email"                       # email protocol
  endpoint  = var.email                     # comes from variables.tf file
  }

locals {
  servers = {
    frontend  = 0 # index of frontend instance in Instance_ids list
    backend   = 1 # index of backend instance in Instance_ids list
  }
}
resource "aws_cloudwatch_metric_alarm" "cpu_alerts" {
  for_each = local.servers

  alarm_name          = "${each.key}-cpu-high"                # alarm name
  alarm_description   = "CPU above 50% on ${each.key} server" # alarm description
  comparison_operator = "GreaterThanThreshold"                # comparison operator
  evaluation_periods  = 1                                     # number of periods to evaluate
  metric_name         = "CPUUtilization"                      # Metric name
  namespace           = "AWS/EC2"                             # AWS/EC2 namespace
  period              = 300                                   # in seconds (5 minutes)
  statistic           = "Average"                             # statistic type
  threshold           = 50                                    # CPU utilization threshold 50%
  alarm_actions       = [aws_sns_topic.cpu_alerts.arn]        # SNS topic ARN for alarm actions

  dimensions = {
    InstanceId = var.Instance_ids[each.value]
    #InstanceId = aws_instance.oneone[each.value].id
  }
}


# {
#   "agent": {
#     "metrics_collection_interval": 60,
#     "run_as_user": "cwagent"
#   },
#   "metrics": {
#     "append_dimensions": {
#       "InstanceId": "${aws:InstanceId}"
#     },
#     "metrics_collected": {
#       "cpu": {
#         "measurement": [
#           "cpu_usage_idle",
#           "cpu_usage_iowait",
#           "cpu_usage_user",
#           "cpu_usage_system"
#         ],
#         "metrics_collection_interval": 60,
#         "totalcpu": true
#       },
#       "mem": {
#         "measurement": [
#           "mem_used_percent"
#         ],
#         "metrics_collection_interval": 60
#       },
#       "disk": {
#         "measurement": [
#           "used_percent"
#         ],
#         "metrics_collection_interval": 60,
#         "resources": [
#           "/"
#         ]
#       }
#     }
#   }
# }




# CloudWatch Alarm for CPU Utilization on backend EC2 instance
# resource "aws_cloudwatch_metric_alarm" "backend_cpu" {
#   alarm_name          = "backend-cpu-high"      # alarm name
#   comparison_operator = "GreaterThanThreshold"  # comparison operator
#   evaluation_periods  = 1                       # number of periods to evaluate
#   metric_name         = "CPUUtilization"        # Metric name
#   namespace           = "AWS/EC2"               # AWS/EC2 namespace
#   period              = 180                     # in seconds (3 minutes)
#   statistic           = "Average"               # statistic type
#   threshold           = 50                      # CPU utilization threshold 50%
#   alarm_description   = "CPU above 50% on backend EC2 instance"
#   alarm_actions       = [aws_sns_topic.cpu_alerts.arn]

#   # Dimension to specify the EC2 instance
#   dimensions = {
#     InstanceId = aws_instance.backend.id
#   }
# }

# resource "aws_cloudwatch_metric_alarm" "frontend_cpu" {
#   alarm_name          = "frontend-cpu-high"     # alarm name
#   comparison_operator = "GreaterThanThreshold"  # comparison operator
#   evaluation_periods  = 1                       # number of periods to evaluate
#   metric_name         = "CPUUtilization"        # Metric name
#   namespace           = "AWS/EC2"               # AWS/EC2 namespace
#   period              = 300                     # in seconds (5 minutes)
#   statistic           = "Average"               # statistic type  
#   threshold           = 50                      # CPU utilization threshold 50%
#   alarm_description   = "CPU above 50% on frontend EC2 instance"
#   alarm_actions       = [aws_sns_topic.cpu_alerts.arn]

#   # Dimension to specify the EC2 instance
#   dimensions = {
#     InstanceId = aws_instance.frontend.id
#   }
# }

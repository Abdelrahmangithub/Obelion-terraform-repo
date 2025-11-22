#variable "name" {
 # description = "Prefix name for resources"
  #type        = string
#}

variable "sns_topic_name" {
  description = "SNS topic name"
  type        = string
}

variable "email" {
  description = "Email for SNS subscription"
  type        = string
}

variable "Instance_ids" {
  description = "List of EC2 instance IDs to monitor"
  type        = list(string)
}

# variable "frontend_instance_id" {
#   description = "Frontend EC2 instance ID"
#   type        = string
# }

# variable "backend_instance_id" {
#   description = "Backend EC2 instance ID"
#   type        = string
# }
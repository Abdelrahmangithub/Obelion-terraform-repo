# Validate module vars (add defaults to your module vars files if missing, e.g., default = null)
terraform validate

# Plan without apply to see what Terraform intends
terraform plan -out=tfplan

# Inspect planned resources (look for VPC/subnet IDs)
terraform show -json tfplan | jq '.planned_values.root_module.resources[] | select(.type | contains("aws_vpc") or contains("aws_subnet") or contains("aws_db_instance") or contains("aws_instance")) | .values'

# If using remote state, pull it
terraform state list | grep -E "(vpc|subnet|db_instance|instance)"
terraform state show 'module.network.aws_vpc.main'  # Replace with your module names

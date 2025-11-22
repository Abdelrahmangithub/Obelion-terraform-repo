module "network" {
  source = "./network"
  vpc_cidr = "10.0.0.0/16"
  public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
}


module "two_instances" {
  source = "./two_instances"
  subnets = module.network.subnets
  vpc_id     = module.network.vpc_id
  instances_sg = module.network.instances_sg
}

module "rds" {
  source = "./rds"
  private_subnets = module.network.private_subnets
  vpc_id     = module.network.vpc_id
  backend_sg = module.network.backend_sg
}

module "cloudwatch_and_SNS" {
  source = "./cloudwatch_and_SNS"
  sns_topic_name = "cpu-alerts-topic"
  email = "abdelrahmanayman000@gmail.com"
  Instance_ids = module.two_instances.instance_ids
  # backend_instance_id = module.two_instances.oneone[1].id
  # frontend_instance_id = module.two_instances.oneone[0].id
}

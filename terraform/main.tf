provider "aws" {
  region = local.location
}

locals {
  instance_type = "t3.micro"
  location      = "ap-southeast-1"
  env           = "dev"
  vpc_cidr      = "10.123.0.0/16"
}

module "networking" {
  source          = "../modules/networking"
  vpc_cidr        = local.vpc_cidr
  access_ip       = var.access_ip
  private_sn_cnt  = 2
  public_sn_cnt   = 2
  db_subnet_group = true
  eks_sg_id       = module.compute.eks_cluster_sg_id
}

module "compute" {
  source          = "../modules/compute"
  instance_type   = local.instance_type
  ssh_key         = "test"
  key_name        = "test"
  public_subnets  = module.networking.public_subnets
  private_subnets = module.networking.private_subnets
  bastion_sg      = module.networking.bastion_sg
  vpc_id          = module.networking.vpc_id
}

module "database" {
  source               = "../modules/database"
  db_storage           = 10
  db_instance_class    = "db.t3.micro"
  db_engine_version    = "8.0"
  db_name              = "test"
  db_user              = "test"
  db_password          = "test12345"
  db_subnet_group_name = module.networking.rds_db_subnet_group[0]
  identifier           = "ee-instance-demo"
  rds_sg               = module.networking.rds_sg
  db_skip_snapshot     = true
}


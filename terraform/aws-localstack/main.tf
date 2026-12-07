locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

module "vpc" {
  source = "./modules/vpc"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
}

module "s3_storage" {
  source = "./modules/s3_storage"

  name_prefix = local.name_prefix
  environment = var.environment
  vpc_id      = module.vpc.vpc_id
}

module "serverless_compute" {
  source = "./modules/serverless_compute"

  name_prefix           = local.name_prefix
  environment           = var.environment
  s3_bucket_id          = module.s3_storage.bucket_id
  s3_bucket_arn         = module.s3_storage.bucket_arn
  public_subnet_id      = module.vpc.public_subnet_ids[0]
  web_security_group_id = module.vpc.web_security_group_id
  ec2_instance_type     = var.ec2_instance_type
  lambda_source_file    = "${path.module}/../../app/lambda/processor.py"
}

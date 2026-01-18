module "vpc" {
  source          = "./modules/vpc"
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  env             = var.env
  availability_zones = var.availability_zones
  private_subnet_az  = var.private_subnet_az
}

module "security_groups" {
  source   = "./modules/security-groups"
  vpc_id   = module.vpc.vpc_id
  my_ip    = var.my_ip
  app_port = var.app_port
  env      = var.env
}
resource "aws_cloudwatch_log_group" "app" {
  name              = "/ecs/app-${var.env}" 
  retention_in_days = 7
}


module "app_task" {
  source = "./modules/ecs-task"
  family = "app"
  cpu    = 512
  memory = 1024
  execution_role_arn = module.iam.ecs_task_execution_role_arn
  container_definitions = jsonencode([
  {
    name  = "app"
    image = var.image_url     
    portMappings = [{  containerPort = 3000,
          hostPort      = 3000 , 
          protocol      = "tcp" },
                    ]
    environment = [
    { name = "REDIS_HOST", value = "redis.service.local" },
    { name = "REDIS_PORT", value = "6379" },
    { name = "MONGO_URL", value = "mongodb://mongo.service.local:27017/database" }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/app-${var.env}"
        "awslogs-region"        = "us-east-1"
        "awslogs-stream-prefix" = "app"
      }
    }
    
  }
  
  ])

}
module "ecs_capacity_provider" {
  source             = "./modules/ecs-capacity"
  env                = var.env
  ecs_cluster_name   = module.ecs_cluster.cluster_name
  instance_type      = "t3.small" 
  instance_profile   = module.iam.ecs_instance_profile_name
  sg_id              = module.security_groups.private_sg_id 
  private_subnet_ids = module.vpc.private_subnet_ids
}


module "app_service" {
  source = "./modules/ecs-service"
  service_name = "app-${var.env}-v1"
  cluster_id = module.ecs_cluster.cluster_id
  task_definition_arn = module.app_task.task_definition_arn
  desired_count = 2
  capacity_provider = module.ecs_capacity_provider.name
  enable_lb = true
  private_subnet_ids = module.vpc.private_subnet_ids
  ecs_task_sg_id = module.security_groups.ecs_task_sg_id
  target_group_arn = module.alb.target_group_arn
  alb_listener = module.alb.listener_arn
  container_name = "app"
  container_port = 3000
  env = var.env
  depends_on = [
    module.redis_service,
    module.mongo_service
  ]
  
}

resource "aws_service_discovery_service" "redis" {
  name = "redis"

  dns_config {
    namespace_id = module.ecs_discovery.namespace_id

    dns_records {
      type = "A"
      ttl  = 10
    }
  }
}

resource "aws_service_discovery_service" "mongo" {
  name = "mongo"

  dns_config {
    namespace_id = module.ecs_discovery.namespace_id

    dns_records {
      type = "A"
      ttl  = 10
    }
  }
}


module "redis_task" {
  source = "./modules/ecs-task"
  family = "redis"
  cpu    = 256
  memory = 512
  execution_role_arn = module.iam.ecs_task_execution_role_arn
  container_definitions = jsonencode([
    {
      name  = "redis"
      image = "redis:7"
      essential = true
      portMappings = [
          {
            containerPort = 6379
            hostPort      = 6379    
            protocol      = "tcp"
          }
        ]

    }
  ])
}

module "mongo_task" {
  source = "./modules/ecs-task"
  family = "mongo"
  cpu    = 256
  memory = 512
  execution_role_arn = module.iam.ecs_task_execution_role_arn
  container_definitions = jsonencode([
    {
      name  = "mongo"
      image = "mongo:5"
      essential = true
      portMappings = [
        {
          containerPort = 27017
          hostPort      = 27017  
          protocol      = "tcp"
        }
      ]
    }
  ])
}





module "alb" {
  source            = "./modules/alb"
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  alb_sg_id         = module.security_groups.alb_sg_id
  app_port          = var.app_port
  env               = var.env
}

module "redis_service" {
  source               = "./modules/ecs-service"
  service_name = "redis-${var.env}-v1"
  cluster_id           = module.ecs_cluster.cluster_id
  task_definition_arn  = module.redis_task.task_definition_arn
  desired_count        = 1
  capacity_provider    = module.ecs_capacity_provider.name
  enable_lb            = false
  private_subnet_ids   = module.vpc.private_subnet_ids
  ecs_task_sg_id       = module.security_groups.redis_sg_id
  target_group_arn     = ""
  enable_discovery   = true
  discovery_arn      = aws_service_discovery_service.redis.arn
  env                  = var.env
}

module "mongo_service" {
  source               = "./modules/ecs-service"
  service_name = "mongo-${var.env}-v1"
  cluster_id           = module.ecs_cluster.cluster_id
  task_definition_arn  = module.mongo_task.task_definition_arn
  desired_count        = 1
  capacity_provider    = module.ecs_capacity_provider.name
  enable_lb            = false
  private_subnet_ids   = module.vpc.private_subnet_ids
  ecs_task_sg_id       = module.security_groups.mongo_sg_id
  target_group_arn     = ""
  enable_discovery   = true
  discovery_arn      = aws_service_discovery_service.mongo.arn
  env                  = var.env
}


module "iam" {
  source = "./modules/iam"
}

module "ecs_cluster" {
  source = "./modules/ecs-cluster"
  env    = var.env
}
module "ecs_discovery" {
  source = "./modules/ecs_discovery"
  vpc_id = module.vpc.vpc_id
}

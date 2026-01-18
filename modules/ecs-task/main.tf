# resource "aws_iam_role" "ecs_task_execution_role" {
#   name = "ecsTaskExecutionRole"

#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [{
#       Effect = "Allow"
#       Principal = {
#         Service = "ecs-tasks.amazonaws.com"
#       }
#       Action = "sts:AssumeRole"
#     }]
#   })
# }
# resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
#   role       = aws_iam_role.ecs_task_execution_role.name
#   policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
# }

# resource "aws_ecs_task_definition" "app" {
#   family                   = "app-${var.env}"
#   requires_compatibilities = ["EC2"]
#   network_mode = "awsvpc"
#   cpu                      = "1024"
#   memory                   = "3072"
#   execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

#   container_definitions = jsonencode([
#     {
#       name  = "app"
#       image = var.image_url
#       essential = true
#       portMappings = [
#         { containerPort = 3000, protocol = "tcp" }
#       ]

#       environment = [
#         { name = "MONGO_URL", value = "mongodb://localhost:27017/database" },
#         { name = "REDIS_HOST", value = "localhost" },
#         { name = "REDIS_PORT", value = "6379" }
#       ]
#       logConfiguration = {
#         logDriver = "awslogs"
#         options = {
#           "awslogs-group"         = "/ecs/${var.env}"
#           "awslogs-region"        = var.region
#           "awslogs-stream-prefix" = "ecs"
#           "awslogs-create-group"  = "true"
#         }
#       }
#     },
#     {
#       name  = "mongo"
#       image = "mongo:5"
#       essential = false
#       portMappings = [
#         { containerPort = 27017,  protocol = "tcp" }
#       ]
#     },
#     {
#       name  = "redis"
#       image = "redis:5"
#       essential = false
#       portMappings = [
#         { containerPort = 6379, protocol = "tcp" }
#       ]
#     }
#   ])
# }


# output "task_definition_arn" {
#   value = aws_ecs_task_definition.app.arn
# }


resource "aws_ecs_task_definition" "this" {
  family                   = var.family
  requires_compatibilities = ["EC2"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = var.execution_role_arn

  container_definitions = var.container_definitions
}


output "task_definition_arn" {
  value = aws_ecs_task_definition.this.arn
}

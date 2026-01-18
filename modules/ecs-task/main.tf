

resource "aws_ecs_task_definition" "this" {
  family                   = var.family
  requires_compatibilities = ["EC2"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = var.execution_role_arn

  container_definitions = var.container_definitions

  tags = {
  Owner = "Rashmika"
}

}


output "task_definition_arn" {
  value = aws_ecs_task_definition.this.arn
}

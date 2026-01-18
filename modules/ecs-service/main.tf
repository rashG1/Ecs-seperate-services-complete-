

resource "aws_ecs_service" "this" {
  name            = var.service_name
  cluster         = var.cluster_id
  task_definition = var.task_definition_arn
  desired_count   = var.desired_count

  capacity_provider_strategy {
    capacity_provider = var.capacity_provider
    weight            = 1
  }
  force_new_deployment = true


  network_configuration {
    subnets         = var.private_subnet_ids
    security_groups = [var.ecs_task_sg_id]
    assign_public_ip = false
  }

  dynamic "load_balancer" {
    for_each = var.enable_lb ? [1] : []
    content {
      target_group_arn = var.target_group_arn
      container_name   = var.container_name
      container_port   = var.container_port
    }
  }

  dynamic "service_registries" {
    for_each = var.enable_discovery ? [1] : []
    content {
      registry_arn = var.discovery_arn
    }
  }

  tags = {
  Owner = "Rashmika"
}

}


output "service_arn" { value = aws_ecs_service.this.arn }
output "service_name" { value = aws_ecs_service.this.name }

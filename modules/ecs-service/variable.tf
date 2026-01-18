variable "cluster_id" {
  description = "ECS cluster ID"
  type        = string
}

variable "task_definition_arn" {
  description = "Task definition ARN for ECS service"
  type        = string
}

variable "target_group_arn" {
  description = "Target group ARN for load balancer"
  type        = string
}



variable "private_subnet_ids" {
  description = "List of private subnet IDs for ECS tasks"
  type        = list(string)
}

variable "ecs_task_sg_id" {
  description = "Security group ID for ECS tasks"
  type        = string
}

variable "desired_count" {
  description = "Number of desired ECS tasks"
  type        = number
  default     = 1
}

variable "capacity_provider" {
  description = "Capacity provider name for ECS service"
  type        = string
}

variable "enable_lb" {
  description = "Whether to enable load balancer"
  type        = bool
  default     = false
}

variable "container_name" {
  description = "Container name in ECS task"
  type        = string
  default     = "app"
}

variable "container_port" {
  description = "Container port for load balancer"
  type        = number
  default     = 3000
}

variable "env" {}

variable "alb_listener" { default = "" }


variable "service_name" {}
variable "enable_discovery" { default = false }
variable "discovery_arn" { default = "" }

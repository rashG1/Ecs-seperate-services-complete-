variable "env" {}

variable "ecs_cluster_name" {}

variable "instance_type" {}

variable "instance_profile" {}

variable "sg_id" {}

variable "private_subnet_ids" {
  type = list(string)
}

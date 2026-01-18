resource "aws_ecs_cluster" "this" {
  name = "app-cluster-${var.env}"
  tags = {
  Owner = "Rashmika"
}

}

resource "aws_service_discovery_private_dns_namespace" "this" {
  name = "service.local"
  vpc  = var.vpc_id

  tags = {
    Owner = "Rashmika"
  }
}

output "namespace_id" {
  value = aws_service_discovery_private_dns_namespace.this.id

}

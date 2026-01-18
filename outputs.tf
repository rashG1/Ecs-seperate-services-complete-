output "vpc_id" {
  value = module.vpc.vpc_id
}

# output "bastion_ip" {
#   value = module.bastion.public_ip
# }

# output "private_ec2_ip" {
#   value = module.private_ec2.private_ip
# }

output "alb_dns" {
  value = module.alb.alb_dns
}

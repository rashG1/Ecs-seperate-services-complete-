# data "aws_ami" "ecs" {
#   most_recent = true
#   owners      = ["amazon"]
#   filter {
#     name   = "name"
#     values = ["amzn2-ami-ecs-hvm-*-x86_64-ebs"]
#   }
# }

# resource "aws_instance" "this" {
#   ami                    = var.use_ecs_ami ? data.aws_ami.ecs.id : var.ami
#   instance_type          = var.instance_type
#   subnet_id              = var.subnet_id
#   key_name               = var.key_name
#   vpc_security_group_ids = [var.sg_id]
#   associate_public_ip_address = var.public_ip
#   iam_instance_profile = var.instance_profile

# user_data = var.use_ecs_ami ? (
#   <<EOF
# #!/bin/bash
# echo ECS_CLUSTER=${var.ecs_cluster_name} >> /etc/ecs/ecs.config
# EOF
# ) : null


#   tags = {
#     Name = "${var.name}-${var.env}"
#   }
# }



# resource "aws_eip" "this" {
#   count    = var.public_ip ? 1 : 0
#   instance = aws_instance.this.id
# }

# output "instance_id" { value = aws_instance.this.id }
# output "public_ip" {
#   value = var.public_ip ? aws_eip.this[0].public_ip : aws_instance.this.public_ip
# }
# output "private_ip" { value = aws_instance.this.private_ip }

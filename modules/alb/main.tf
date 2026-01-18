resource "aws_lb" "this" {
  name               = "app-alb-${var.env}"
  load_balancer_type = "application"
  subnets            = var.public_subnet_ids
  security_groups    = [var.alb_sg_id]

  tags = {
    Owner = "Rashmika"
  }
}

resource "aws_lb_target_group" "this" {
  port        = var.app_port      
  protocol    = "HTTP"
  target_type = "ip"         
  vpc_id      = var.vpc_id

  health_check {
    path                = "/health"      
    port                = "traffic-port"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200-399"
  }
  tags = {
    Owner = "Rashmika"
  }
}




resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
  tags = {
    Owner = "Rashmika"
  }
}

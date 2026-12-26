resource "aws_security_group" "minecraft_nlb" {
  name        = "${var.project_name}-minecraft-nlb"
  description = "Public Minecraft traffic to the network load balancer"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-minecraft-nlb"
  }
}

resource "aws_vpc_security_group_ingress_rule" "minecraft_nlb_game" {
  security_group_id = aws_security_group.minecraft_nlb.id
  description       = "Minecraft Java clients"
  ip_protocol       = "tcp"
  from_port         = var.minecraft_port
  to_port           = var.minecraft_port
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_security_group" "minecraft_task" {
  name        = "${var.project_name}-minecraft-task"
  description = "Minecraft task accepts traffic from the NLB and reaches EFS"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-minecraft-task"
  }
}

resource "aws_vpc_security_group_ingress_rule" "minecraft_task_game" {
  security_group_id            = aws_security_group.minecraft_task.id
  description                  = "Game traffic from the network load balancer"
  ip_protocol                  = "tcp"
  from_port                    = var.minecraft_port
  to_port                      = var.minecraft_port
  referenced_security_group_id = aws_security_group.minecraft_nlb.id
}

resource "aws_vpc_security_group_egress_rule" "minecraft_task_all" {
  security_group_id = aws_security_group.minecraft_task.id
  description       = "Outbound access for server updates and EFS"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "minecraft_nlb_to_task" {
  security_group_id            = aws_security_group.minecraft_nlb.id
  description                  = "Forward health checks and game traffic to the task"
  ip_protocol                  = "tcp"
  from_port                    = var.minecraft_port
  to_port                      = var.minecraft_port
  referenced_security_group_id = aws_security_group.minecraft_task.id
}

resource "aws_security_group" "efs" {
  name        = "${var.project_name}-efs"
  description = "NFS access from the Minecraft task only"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-efs"
  }
}

resource "aws_vpc_security_group_ingress_rule" "efs_nfs" {
  security_group_id            = aws_security_group.efs.id
  description                  = "NFS from the Minecraft task"
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
  referenced_security_group_id = aws_security_group.minecraft_task.id
}

resource "aws_lb" "minecraft" {
  #checkov:skip=CKV_AWS_150:The stack is destroyed after each demo to save cost, so deletion protection would get in the way.
  #checkov:skip=CKV_AWS_91:NLB access logs only cover TLS listeners; this listener is plain TCP for Minecraft.
  name               = "${var.project_name}-minecraft"
  internal           = false
  load_balancer_type = "network"
  subnets            = aws_subnet.public[*].id
  security_groups    = [aws_security_group.minecraft_nlb.id]

  enable_cross_zone_load_balancing = true

  depends_on = [
    aws_vpc_security_group_ingress_rule.minecraft_nlb_game,
    aws_vpc_security_group_egress_rule.minecraft_nlb_to_task
  ]

  tags = {
    Name = "${var.project_name}-minecraft"
  }
}

resource "aws_lb_target_group" "minecraft" {
  name        = "${var.project_name}-minecraft"
  port        = var.minecraft_port
  protocol    = "TCP"
  target_type = "ip"
  vpc_id      = aws_vpc.main.id

  # The default is 300 seconds, and ECS waits for it before it stops the old server.
  # Only one server may run at a time, so a long wait only makes the outage longer.
  deregistration_delay = 10

  # Send players to a new server after about 20 seconds instead of 90.
  health_check {
    protocol            = "TCP"
    port                = "traffic-port"
    interval            = 10
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "${var.project_name}-minecraft"
  }
}

resource "aws_lb_listener" "minecraft" {
  load_balancer_arn = aws_lb.minecraft.arn
  port              = var.minecraft_port
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.minecraft.arn
  }
}

data "aws_iam_policy_document" "ecs_tasks_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "minecraft_execution" {
  name               = "${var.project_name}-minecraft-execution"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume_role.json
}

resource "aws_iam_role_policy_attachment" "minecraft_execution" {
  role       = aws_iam_role.minecraft_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "minecraft_task" {
  name               = "${var.project_name}-minecraft-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_assume_role.json
}

data "aws_iam_policy_document" "minecraft_task_efs" {
  statement {
    sid       = "MountMinecraftWorldThroughAccessPoint"
    actions   = ["elasticfilesystem:ClientMount", "elasticfilesystem:ClientWrite"]
    resources = [aws_efs_file_system.minecraft.arn]

    condition {
      test     = "StringEquals"
      variable = "elasticfilesystem:AccessPointArn"
      values   = [aws_efs_access_point.minecraft.arn]
    }
  }
}

resource "aws_iam_role_policy" "minecraft_task_efs" {
  name   = "${var.project_name}-minecraft-efs"
  role   = aws_iam_role.minecraft_task.id
  policy = data.aws_iam_policy_document.minecraft_task_efs.json
}

resource "aws_cloudwatch_log_group" "minecraft" {
  #checkov:skip=CKV_AWS_158:Game server logs hold no sensitive data; CloudWatch encrypts them at rest by default.
  #checkov:skip=CKV_AWS_338:30 days of logs is enough for a course project and keeps storage costs down.
  name              = "/ecs/${var.project_name}/minecraft"
  retention_in_days = var.log_retention_days
}

resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_ecs_task_definition" "minecraft" {
  family                   = "${var.project_name}-minecraft"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.minecraft_cpu
  memory                   = var.minecraft_memory
  execution_role_arn       = aws_iam_role.minecraft_execution.arn
  task_role_arn            = aws_iam_role.minecraft_task.arn

  # Writable scratch space, because the container root filesystem is read-only.
  volume {
    name = "tmp"
  }

  volume {
    name = "minecraft-world"

    efs_volume_configuration {
      file_system_id     = aws_efs_file_system.minecraft.id
      root_directory     = "/"
      transit_encryption = "ENABLED"

      authorization_config {
        access_point_id = aws_efs_access_point.minecraft.id
        iam             = "ENABLED"
      }
    }
  }

  container_definitions = jsonencode([
    {
      name = "minecraft"
      # Placeholder tag: GitHub Actions replaces it with sha-<commit> on every deploy.
      image       = "${aws_ecr_repository.minecraft.repository_url}:not-deployed-yet"
      essential   = true
      stopTimeout = 120

      # Run as the same non-root user that owns the EFS access point.
      user                   = "1000:1000"
      readonlyRootFilesystem = true

      portMappings = [
        {
          name          = "minecraft"
          containerPort = var.minecraft_port
          hostPort      = var.minecraft_port
          protocol      = "tcp"
        }
      ]

      environment = [
        # Java reads this variable by itself: heap size and Minecraft EULA acceptance.
        {
          name  = "JAVA_TOOL_OPTIONS"
          value = "-Xmx${var.minecraft_heap} -Dcom.mojang.eula.agree=${var.minecraft_eula_accepted}"
        }
      ]

      mountPoints = [
        {
          sourceVolume  = "minecraft-world"
          containerPath = "/data"
          readOnly      = false
        },
        {
          sourceVolume  = "tmp"
          containerPath = "/tmp"
          readOnly      = false
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.minecraft.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "minecraft"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "minecraft" {
  name             = "${var.project_name}-minecraft"
  cluster          = aws_ecs_cluster.main.id
  task_definition  = aws_ecs_task_definition.minecraft.arn
  desired_count    = 0 # The first pipeline deploy pushes the image and starts the server.
  launch_type      = "FARGATE"
  platform_version = "LATEST"

  # Keep one writer on the shared Minecraft world during task replacements.
  deployment_minimum_healthy_percent = 0
  deployment_maximum_percent         = 100
  health_check_grace_period_seconds  = 180

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.minecraft_task.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.minecraft.arn
    container_name   = "minecraft"
    container_port   = var.minecraft_port
  }

  # GitHub Actions registers new task-definition revisions and sets the count to 1.
  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  depends_on = [
    aws_efs_mount_target.minecraft,
    aws_efs_file_system_policy.minecraft,
    aws_lb_listener.minecraft,
    aws_iam_role_policy_attachment.minecraft_execution,
    aws_iam_role_policy.minecraft_task_efs,
    aws_vpc_security_group_ingress_rule.minecraft_task_game,
    aws_vpc_security_group_egress_rule.minecraft_task_all,
    aws_vpc_security_group_ingress_rule.efs_nfs
  ]
}

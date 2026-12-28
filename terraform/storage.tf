# The EFS disk with the world has its own Terraform state in world/, so destroying
# this stack does not delete it. Apply world/ first; its outputs are read here.
data "terraform_remote_state" "world" {
  backend = "local"

  config = {
    path = "${path.module}/world/terraform.tfstate"
  }
}

locals {
  world = data.terraform_remote_state.world.outputs
}

resource "aws_efs_mount_target" "minecraft" {
  count           = 2
  file_system_id  = local.world.file_system_id
  subnet_id       = aws_subnet.private[count.index].id
  security_groups = [aws_security_group.efs.id]

  depends_on = [aws_vpc_security_group_ingress_rule.efs_nfs]
}

data "aws_iam_policy_document" "minecraft_efs" {
  statement {
    sid    = "AllowTaskRoleThroughMinecraftAccessPoint"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.minecraft_task.arn]
    }

    actions = ["elasticfilesystem:ClientMount", "elasticfilesystem:ClientWrite"]
    resources = [
      local.world.file_system_arn
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["true"]
    }

    condition {
      test     = "StringEquals"
      variable = "elasticfilesystem:AccessPointArn"
      values   = [local.world.access_point_arn]
    }
  }
}

resource "aws_efs_file_system_policy" "minecraft" {
  file_system_id = local.world.file_system_id
  policy         = data.aws_iam_policy_document.minecraft_efs.json
}

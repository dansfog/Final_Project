# Same access as the AWS default key policy, written out so it is reviewable:
# the account's IAM policies decide who may use the key.
data "aws_iam_policy_document" "efs_kms" {
  #checkov:skip=CKV_AWS_109:Key policies apply only to this key; this is the AWS default key policy.
  #checkov:skip=CKV_AWS_111:Key policies apply only to this key; this is the AWS default key policy.
  #checkov:skip=CKV_AWS_356:In a key policy "*" means this key, not every resource.
  statement {
    sid       = "AllowAccountIamPolicies"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}

resource "aws_kms_key" "efs" {
  description             = "Encrypt Minecraft world data for ${var.project_name}"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy                  = data.aws_iam_policy_document.efs_kms.json
}

resource "aws_kms_alias" "efs" {
  name          = "alias/${var.project_name}-efs"
  target_key_id = aws_kms_key.efs.key_id
}

resource "aws_efs_file_system" "minecraft" {
  encrypted  = true
  kms_key_id = aws_kms_key.efs.arn

  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  tags = {
    Name = "${var.project_name}-minecraft-world"
  }
}

resource "aws_efs_access_point" "minecraft" {
  file_system_id = aws_efs_file_system.minecraft.id

  posix_user {
    uid = 1000
    gid = 1000
  }

  root_directory {
    path = "/minecraft"

    creation_info {
      owner_uid   = 1000
      owner_gid   = 1000
      permissions = "0770"
    }
  }

  tags = {
    Name = "${var.project_name}-minecraft-world"
  }
}

resource "aws_efs_mount_target" "minecraft" {
  count           = 2
  file_system_id  = aws_efs_file_system.minecraft.id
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
      aws_efs_file_system.minecraft.arn
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["true"]
    }

    condition {
      test     = "StringEquals"
      variable = "elasticfilesystem:AccessPointArn"
      values   = [aws_efs_access_point.minecraft.arn]
    }
  }
}

resource "aws_efs_file_system_policy" "minecraft" {
  file_system_id = aws_efs_file_system.minecraft.id
  policy         = data.aws_iam_policy_document.minecraft_efs.json
}

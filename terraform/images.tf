resource "aws_ecr_repository" "minecraft" {
  #checkov:skip=CKV_AWS_136:Images are public software and AES256 encrypts them at rest; switching to KMS would replace the repository.
  name                 = "${var.project_name}/minecraft"
  image_tag_mutability = "IMMUTABLE"

  # Lets "terraform destroy" remove the repository together with its images.
  # The pipeline builds them again from Git.
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name = "${var.project_name}-minecraft"
  }
}

resource "aws_ecr_lifecycle_policy" "minecraft" {
  repository = aws_ecr_repository.minecraft.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Remove untagged build artifacts after one day"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Keep the 20 most recent immutable release images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 20
        }
        action = { type = "expire" }
      }
    ]
  })
}

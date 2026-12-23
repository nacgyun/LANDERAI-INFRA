resource "aws_ecr_repository" "revision_worker" {
  name = "${var.project_name}-${var.environment}-revision-worker"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = var.tags
}

data "aws_iam_policy_document" "revision_worker_ecr" {
  statement {
    actions = [
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
    ]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_ecr_repository_policy" "revision_worker" {
  repository = aws_ecr_repository.revision_worker.name
  policy     = data.aws_iam_policy_document.revision_worker_ecr.json
}

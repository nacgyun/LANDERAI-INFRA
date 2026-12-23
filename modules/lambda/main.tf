locals {
  function_name = "${var.project_name}-${var.environment}-${var.lambda_name}"

  common_tags = merge(
    {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Project     = var.project_name
    },
    var.tags
  )
}

data "archive_file" "this" {
  count       = var.image_uri == null ? 1 : 0
  type        = "zip"
  source_file = var.source_file
  source_dir  = var.source_dir
  output_path = var.output_path
  excludes    = var.source_dir != null ? var.excludes : null
}

resource "aws_cloudwatch_log_group" "this" {
  name              = "/aws/lambda/${local.function_name}"
  retention_in_days = var.log_retention_days

  tags = local.common_tags
}

resource "aws_lambda_function" "this" {
  function_name = local.function_name
  description   = var.description

  package_type     = var.image_uri == null ? "Zip" : "Image"
  filename         = var.image_uri == null ? data.archive_file.this[0].output_path : null
  source_code_hash = var.image_uri == null ? data.archive_file.this[0].output_base64sha256 : null
  image_uri        = var.image_uri

  role    = var.role_arn
  handler = var.image_uri == null ? var.handler : null
  runtime = var.image_uri == null ? var.runtime : null

  architectures                  = var.architectures
  memory_size                    = var.memory_size
  timeout                        = var.timeout
  reserved_concurrent_executions = var.reserved_concurrent_executions

  environment {
    variables = merge(
      {
        ENVIRONMENT  = var.environment
        PROJECT_NAME = var.project_name
      },
      var.environment_variables
    )
  }

  depends_on = [
    aws_cloudwatch_log_group.this
  ]

  lifecycle {
    ignore_changes = [
      filename,
      source_code_hash,
      image_uri,
    ]
  }

  tags = local.common_tags
}

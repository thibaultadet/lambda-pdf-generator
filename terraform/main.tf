locals {
  archive_output_path = "${path.module}/${var.function_name}.zip"
}

resource "aws_iam_role" "lambda_exec" {
  name               = "${var.project_name}-exec"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "basic_logs" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

data "archive_file" "lambda_zip" {
  type        = "zip"
  output_path = local.archive_output_path

  source {
    content  = file("${path.module}/../src/index.js")
    filename = "src/index.js"
  }

  source {
    content  = file("${path.module}/../package.json")
    filename = "package.json"
  }

  source_dir  = "${path.module}/../node_modules"
  excludes    = []
}

resource "aws_lambda_function" "pdf_generator" {
  function_name = var.function_name
  role          = aws_iam_role.lambda_exec.arn
  handler       = "src/index.handler"
  runtime       = "nodejs20.x"
  architectures = ["x86_64"]

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  memory_size = var.memory_size
  timeout     = var.timeout

  environment {
    variables = {
      NODE_OPTIONS = "--enable-source-maps"
    }
  }
}



data "archive_file" "rds_scheduler_zip" {
  type        = "zip"
  source_file = "${path.module}/rds_scheduler.py"
  output_path = "${path.module}/rds_scheduler.zip"
}

resource "aws_iam_role" "rds_scheduler_role" {
  name = "umb-tf-rds-scheduler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "rds_scheduler_policy" {
  name = "umb-tf-rds-scheduler-policy"
  role = aws_iam_role.rds_scheduler_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "rds:DescribeDBInstances",
          "rds:StopDBInstance",
          "rds:StartDBInstance"
        ]
        Resource = "arn:aws:rds:eu-north-1:*:db:umb-tf-db-001"
      },
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:eu-north-1:*:*"
      }
    ]
  })
}

resource "aws_lambda_function" "rds_scheduler" {
  filename         = data.archive_file.rds_scheduler_zip.output_path
  function_name    = "umb-tf-rds-scheduler"
  role             = aws_iam_role.rds_scheduler_role.arn
  handler          = "rds_scheduler.lambda_handler"
  runtime          = "python3.12"
  source_code_hash = data.archive_file.rds_scheduler_zip.output_base64sha256
  timeout          = 15

  environment {
    variables = {
      DB_INSTANCE_IDENTIFIER = "umb-tf-db-001"
    }
  }
}

resource "aws_iam_role" "scheduler_invoke_role" {
  name = "umb-tf-eventbridge-rds-invoke-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "scheduler.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "scheduler_invoke_policy" {
  name = "umb-tf-eventbridge-rds-invoke-policy"
  role = aws_iam_role.scheduler_invoke_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "lambda:InvokeFunction"
      Resource = aws_lambda_function.rds_scheduler.arn
    }]
  })
}

resource "aws_scheduler_schedule" "stop_rds_night" {
  name       = "umb-tf-stop-rds-night"
  group_name = "default"

  flexible_time_window {
    mode = "OFF"
  }

  schedule_expression          = "cron(0 12 * * ? *)"
  schedule_expression_timezone = "UTC"

  target {
    arn      = aws_lambda_function.rds_scheduler.arn
    role_arn = aws_iam_role.scheduler_invoke_role.arn
    input    = jsonencode({ action = "stop" })
  }
}

resource "aws_scheduler_schedule" "start_rds_morning" {
  name       = "umb-tf-start-rds-morning"
  group_name = "default"

  flexible_time_window {
    mode = "OFF"
  }

  schedule_expression          = "cron(0 9 ? * MON-FRI *)"
  schedule_expression_timezone = "UTC"

  target {
    arn      = aws_lambda_function.rds_scheduler.arn
    role_arn = aws_iam_role.scheduler_invoke_role.arn
    input    = jsonencode({ action = "start" })
  }
}

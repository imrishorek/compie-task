resource "aws_secretsmanager_secret" "example" {
  name        = "compie-secret"
  description = "This is a secret"

  tags = {
    Environment = var.env
  }
}

resource "aws_secretsmanager_secret_version" "example" {
  secret_id     = aws_secretsmanager_secret.example.id
  secret_string = jsonencode({
    username = "admin",
    password = "password"
  })
}

resource "aws_secretsmanager_secret_policy" "example_policy" {
  secret_arn = aws_secretsmanager_secret.example.arn

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          AWS = "arn:aws:iam::${var.external_account_id}:root"
        },
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ],
        Resource = aws_secretsmanager_secret.example.arn
      }
    ]
  })
}

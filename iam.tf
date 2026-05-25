# IAM User for daily work (limited permissions)
resource "aws_iam_user" "developer" {
  name = "vscode-developer-${random_id.suffix.hex}"
  
  tags = {
    Environment = "development"
    Project     = "cloud-vscode"
  }
}

# IAM Group for developers
resource "aws_iam_group" "developers" {
  name = "vscode-developers-${random_id.suffix.hex}"
}

# Add user to group
resource "aws_iam_group_membership" "developer" {
  name  = "developer-membership"
  users = [aws_iam_user.developer.name]
  group = aws_iam_group.developers.name
}

# Policy for EC2 management (only start/stop this specific instance)
resource "aws_iam_policy" "ec2_manage" {
  name        = "vscode-ec2-manage-${random_id.suffix.hex}"
  description = "Allow start/stop of VS Code EC2 instance"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:StartInstances",
          "ec2:StopInstances",
          "ec2:DescribeInstances"
        ]
        Resource = aws_instance.dev.arn
      },
      {
        Effect = "Allow"
        Action = "ec2:DescribeInstanceStatus"
        Resource = "*"
      }
    ]
  })
}

# Policy for S3 access (only your buckets)
resource "aws_iam_policy" "s3_access" {
  name        = "vscode-s3-access-${random_id.suffix.hex}"
  description = "Access to VS Code S3 buckets"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.code_backup.arn,
          "${aws_s3_bucket.code_backup.arn}/*"
        ]
      }
    ]
  })
}

# Attach policies to group
resource "aws_iam_group_policy_attachment" "ec2_manage" {
  group      = aws_iam_group.developers.name
  policy_arn = aws_iam_policy.ec2_manage.arn
}

resource "aws_iam_group_policy_attachment" "s3_access" {
  group      = aws_iam_group.developers.name
  policy_arn = aws_iam_policy.s3_access.arn
}

# Create access keys for the developer user
resource "aws_iam_access_key" "developer" {
  user = aws_iam_user.developer.name
}
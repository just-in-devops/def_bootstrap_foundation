resource "aws_kms_key" "bootstrap" {
  description             = "${local.name_prefix}-kms"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  policy = data.aws_iam_policy_document.kms_policy.json

  depends_on = [aws_iam_role.replication]
}

data "aws_iam_policy_document" "kms_policy" {
  # 0. Allow S3 Replication Role
  statement {
    sid = "AllowS3ReplicationRoleDecrypt"

    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.replication.arn]
    }

    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:DescribeKey",
      "kms:GenerateDataKey"
    ]

    resources = ["*"]
  }

  # 1. Allow IAM users in the account to manage the key
  statement {
    sid = "AllowRootAdmin"
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.account_id}:root"]
    }
    actions = [
      "kms:Describe*",
      "kms:Get*",
      "kms:List*",
      "kms:Put*",
      "kms:Update*",
      "kms:Enable*",
      "kms:Disable*",
      "kms:ScheduleKeyDeletion",
      "kms:CancelKeyDeletion",
      "kms:Create*"
    ]
    resources = ["*"]
  }

  # 2. Allow Terraform Usage
  statement {
    sid = "AllowTerraformUsage"
    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.terraform_execution.arn]
    }
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey",
      "kms:DescribeKey"
    ]
    resources = ["*"]
  }

  # 3. Allow CloudWatch Logs to encrypt/decrypt using this key
  statement {
    sid = "AllowCloudWatchLogs"
    principals {
      type        = "Service"
      identifiers = ["logs.${var.region}.amazonaws.com"]
    }
    actions = [
      "kms:Encrypt*",
      "kms:Decrypt*",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:Describe*"
    ]
    resources = ["*"]

    # Restrict usage to logs in this specific account for security
    condition {
      test     = "ArnLike"
      variable = "kms:EncryptionContext:aws:logs:arn"
      values   = ["arn:aws:logs:${var.region}:${local.account_id}:log-group:*"]
    }
  }
}

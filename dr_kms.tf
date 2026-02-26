data "aws_iam_policy_document" "dr_kms_policy" {
  # 0. Allow S3 Replication Role
  statement {
    sid = "AllowS3ReplicationRoleEncrypt"

    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.replication.arn]
    }

    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]

    resources = ["*"]
  }

  # 1. Allow Root Admin
  statement {
    sid = "AllowRootAdmin"
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.account_id}:root"]
    }
    actions = [
      "kms:*"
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
}

resource "aws_kms_key" "dr_state" {
  description             = "DR Terraform State Key"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.dr_kms_policy.json
  depends_on              = [aws_iam_role.replication]
}

resource "aws_kms_alias" "dr_state" {
  name          = "alias/dl-logistics-bootstrap-dr"
  target_key_id = aws_kms_key.dr_state.key_id
}

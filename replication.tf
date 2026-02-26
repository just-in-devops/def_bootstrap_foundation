############################################################
# Data Lookup - Primary State Bucket
############################################################

data "aws_s3_bucket" "primary" {
  bucket = "dl-logistics-bootstrap-tfstate-${local.account_id}"
}

############################################################
# DR State Bucket
############################################################

resource "aws_s3_bucket" "tfstate_dr" {
  bucket = "dl-logistics-bootstrap-tfstate-dr-${local.account_id}"
}

resource "aws_s3_bucket_versioning" "tfstate_dr" {
  bucket = aws_s3_bucket.tfstate_dr.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate_dr" {
  bucket = aws_s3_bucket.tfstate_dr.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.dr_state.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

############################################################
# Replication Role
############################################################

resource "aws_iam_role" "replication" {
  name = "${local.name_prefix}-s3-replication-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "s3.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "replication" {
  role = aws_iam_role.replication.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetReplicationConfiguration",
          "s3:ListBucket"
        ]
        Resource = data.aws_s3_bucket.primary.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObjectVersion",
          "s3:GetObjectVersionAcl",
          "s3:GetObjectVersionTagging",
          "s3:GetObjectVersionForReplication"
        ]
        Resource = "${data.aws_s3_bucket.primary.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags"
        ]
        Resource = "${aws_s3_bucket.tfstate_dr.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = [
          aws_kms_key.bootstrap.arn,
          aws_kms_key.dr_state.arn
        ]
      }
    ]
  })
}

############################################################
# Replication Configuration
############################################################
resource "aws_s3_bucket_replication_configuration" "replication" {
  bucket = data.aws_s3_bucket.primary.id
  role   = aws_iam_role.replication.arn

  rule {
    id     = "tfstate-replication"
    status = "Enabled"

    filter {
      prefix = ""
    }

    source_selection_criteria {
      sse_kms_encrypted_objects {
        status = "Enabled"
      }
    }

    destination {
      bucket        = aws_s3_bucket.tfstate_dr.arn
      storage_class = "STANDARD"

      encryption_configuration {
        replica_kms_key_id = aws_kms_key.dr_state.arn
      }
    }

    delete_marker_replication {
      status = "Enabled"
    }
  }

  depends_on = [
    aws_s3_bucket_versioning.tfstate_dr
  ]
}

output "state_bucket" {
  value = aws_s3_bucket.tf_state.bucket
}

output "terraform_execution_role" {
  value = aws_iam_role.terraform_execution.arn
}

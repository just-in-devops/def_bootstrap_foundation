# Add KMS Deletion Alarm
resource "aws_cloudwatch_metric_alarm" "kms_delete_alarm" {
  alarm_name          = "KMS-Deletion-Attempt"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "CMKDeletion"
  namespace           = "AWS/KMS"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "Alarm on KMS deletion scheduling"
}

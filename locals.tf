data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id

  name_prefix = "${var.org}-${var.mission}-${var.environment}"

  common_tags = {
    Organization       = var.org
    Mission            = var.mission
    Environment        = var.environment
    ManagedBy          = "Terraform"
    ComplianceBoundary = "JSP604"
    DataClassification = "OFFICIAL-SENSITIVE"
  }
}

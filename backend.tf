terraform {
  backend "s3" {
    bucket       = "dl-logistics-bootstrap-tfstate-277089530920"
    key          = "bootstrap/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

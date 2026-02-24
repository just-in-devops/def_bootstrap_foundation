variable "region" {
  type    = string
  default = "us-east-1"
}

variable "org" {
  type    = string
  default = "dl"
}

variable "mission" {
  type    = string
  default = "logistics"
}

variable "environment" {
  type    = string
  default = "bootstrap"
}

variable "log_retention_days" {
  type    = number
  default = 365
}

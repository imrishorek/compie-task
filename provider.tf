provider "aws" {
  profile = "default"
  region  = var.aws_region
}

# Optional: Define the default account ID (if needed in outputs or elsewhere)
variable "aws_account_id" {
  description = 905418477494
  type        = string
  default     = 905418477494
}

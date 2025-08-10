variable "aws_profile" {
  description = "The AWS profile to use"
  type        = string
  default     = "Imri" 
}

variable "aws_region" {
  description = "The AWS region to deploy the resources"
  type        = string
  default     = "il-central-1" 
}

variable "admin_phone_numbers" {
  description = "List of phone numbers for SMS alerts"
  type        = list(string)
  default     = ["+972546610754"]  
}

variable "env" {
  description = "The name of environment"
  type        = string
  default     = "compie"
}

variable "external_account_id" {
  description = "The AWS account ID to grant read-only access to the secret"
  type        = string
  default     = 905418477494
}

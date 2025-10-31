variable "project_name" {
  description = "Project name prefix"
  type        = string
  default     = "lambda-pdf-generator"
}

variable "function_name" {
  description = "Lambda function name"
  type        = string
  default     = "pdf-generator"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-3"
}

variable "memory_size" {
  description = "Lambda memory size (MB)"
  type        = number
  default     = 2048
}

variable "timeout" {
  description = "Lambda timeout (seconds)"
  type        = number
  default     = 30
}



variable "api_name" {
  description = "REST API Gateway name"
  type        = string
}

variable "api_description" {
  description = "REST API Gateway description"
  type        = string
  default     = "REST API with DynamoDB integration"
}

variable "stage_name" {
  description = "API Gateway stage name"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for resource names (IAM roles, API keys, etc.)"
  type        = string
}

variable "resource_path" {
  description = "Resource path (e.g., 'status')"
  type        = string
}

variable "path_parameter_name" {
  description = "Path parameter name (e.g., 'jobId')"
  type        = string
  default     = "id"
}

variable "dynamodb_table_name" {
  description = "DynamoDB table name"
  type        = string
}

variable "dynamodb_table_arn" {
  description = "DynamoDB table ARN"
  type        = string
}

variable "dynamodb_partition_key_name" {
  description = "DynamoDB partition key name"
  type        = string
}

variable "enable_cors" {
  description = "Enable CORS (OPTIONS method)"
  type        = bool
  default     = true
}

variable "response_template" {
  description = "Custom VTL response template. If null, returns the full Item"
  type        = string
  default     = null
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

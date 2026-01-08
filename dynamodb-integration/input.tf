variable "api_gateway_id" {
  description = "REST API Gateway ID"
  type        = string
}

variable "api_gateway_root_id" {
  description = "REST API Gateway root resource ID"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for resource names (IAM roles)"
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

variable "api_key_required" {
  description = "Whether API key is required for this endpoint"
  type        = bool
  default     = true
}

variable "enable_cors" {
  description = "Enable CORS (OPTIONS method)"
  type        = bool
  default     = true
}

variable "response_template" {
  description = "Custom VTL response template. If null, uses default template that returns the Item"
  type        = string
  default     = null
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

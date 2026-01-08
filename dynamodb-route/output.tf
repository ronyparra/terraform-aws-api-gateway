output "api_id" {
  description = "REST API Gateway ID"
  value       = aws_api_gateway_rest_api.main.id
}

output "api_name" {
  description = "REST API Gateway name"
  value       = aws_api_gateway_rest_api.main.name
}

output "api_endpoint" {
  description = "API Gateway invoke URL"
  value       = aws_api_gateway_stage.main.invoke_url
}

output "api_execution_arn" {
  description = "API Gateway execution ARN"
  value       = aws_api_gateway_rest_api.main.execution_arn
}

output "api_root_resource_id" {
  description = "API Gateway root resource ID"
  value       = aws_api_gateway_rest_api.main.root_resource_id
}

output "stage_name" {
  description = "API Gateway stage name"
  value       = aws_api_gateway_stage.main.stage_name
}

output "api_key_id" {
  description = "API Key ID"
  value       = aws_api_gateway_api_key.main.id
}

output "api_key_value" {
  description = "API Key value (sensitive)"
  value       = aws_api_gateway_api_key.main.value
  sensitive   = true
}

output "usage_plan_id" {
  description = "Usage Plan ID"
  value       = aws_api_gateway_usage_plan.main.id
}

output "endpoint_url" {
  description = "Full endpoint URL for GET requests"
  value       = "${aws_api_gateway_stage.main.invoke_url}/${var.resource_path}/{${var.path_parameter_name}}"
}

output "iam_role_arn" {
  description = "IAM Role ARN for API Gateway to DynamoDB access"
  value       = aws_iam_role.apigw_dynamodb.arn
}

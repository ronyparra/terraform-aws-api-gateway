output "resource_id" {
  description = "API Gateway resource ID for the main path"
  value       = aws_api_gateway_resource.main.id
}

output "parameter_resource_id" {
  description = "API Gateway resource ID for the parameter path"
  value       = aws_api_gateway_resource.parameter.id
}

output "iam_role_arn" {
  description = "IAM Role ARN for API Gateway to DynamoDB access"
  value       = aws_iam_role.apigw_dynamodb.arn
}

output "iam_role_name" {
  description = "IAM Role name for API Gateway to DynamoDB access"
  value       = aws_iam_role.apigw_dynamodb.name
}

output "method_id" {
  description = "API Gateway method ID for GET"
  value       = aws_api_gateway_method.get.id
}

output "integration_id" {
  description = "API Gateway integration ID"
  value       = aws_api_gateway_integration.dynamodb.id
}

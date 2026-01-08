# DynamoDB Integration for API Gateway (Read-Only)
# Allows direct integration between API Gateway and DynamoDB GetItem without Lambda
# Requires API Key for authentication

# Get AWS region
data "aws_region" "current" {}

# Create resource path (e.g., /status)
resource "aws_api_gateway_resource" "main" {
  rest_api_id = var.api_gateway_id
  parent_id   = var.api_gateway_root_id
  path_part   = var.resource_path
}

# Create parameter resource (e.g., /status/{id})
resource "aws_api_gateway_resource" "parameter" {
  rest_api_id = var.api_gateway_id
  parent_id   = aws_api_gateway_resource.main.id
  path_part   = "{${var.path_parameter_name}}"
}

# GET method with API Key
resource "aws_api_gateway_method" "get" {
  rest_api_id      = var.api_gateway_id
  resource_id      = aws_api_gateway_resource.parameter.id
  http_method      = "GET"
  authorization    = "NONE"
  api_key_required = var.api_key_required

  request_parameters = {
    "method.request.path.${var.path_parameter_name}" = true
  }
}

# IAM Role for API Gateway to access DynamoDB
resource "aws_iam_role" "apigw_dynamodb" {
  name = "${var.name_prefix}-apigw-dynamodb-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "apigateway.amazonaws.com"
        }
      }
    ]
  })

  tags = var.common_tags
}

# IAM Policy for DynamoDB GetItem (read-only)
resource "aws_iam_role_policy" "apigw_dynamodb" {
  name = "${var.name_prefix}-apigw-dynamodb-policy"
  role = aws_iam_role.apigw_dynamodb.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["dynamodb:GetItem"]
        Resource = var.dynamodb_table_arn
      }
    ]
  })
}

# DynamoDB GetItem Integration
resource "aws_api_gateway_integration" "dynamodb" {
  rest_api_id             = var.api_gateway_id
  resource_id             = aws_api_gateway_resource.parameter.id
  http_method             = aws_api_gateway_method.get.http_method
  integration_http_method = "POST"
  type                    = "AWS"
  uri                     = "arn:aws:apigateway:${data.aws_region.current.name}:dynamodb:action/GetItem"
  credentials             = aws_iam_role.apigw_dynamodb.arn

  request_templates = {
    "application/json" = jsonencode({
      TableName = var.dynamodb_table_name
      Key = {
        "${var.dynamodb_partition_key_name}" = {
          S = "$input.params('${var.path_parameter_name}')"
        }
      }
    })
  }

  passthrough_behavior = "WHEN_NO_TEMPLATES"
}

# Integration Response - 200 OK
resource "aws_api_gateway_integration_response" "success" {
  rest_api_id = var.api_gateway_id
  resource_id = aws_api_gateway_resource.parameter.id
  http_method = aws_api_gateway_method.get.http_method
  status_code = aws_api_gateway_method_response.status_200.status_code

  response_templates = {
    "application/json" = var.response_template != null ? var.response_template : "$input.path('$.Item')"
  }

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin" = "'*'"
  }

  depends_on = [aws_api_gateway_integration.dynamodb]
}

# Method Response - 200
resource "aws_api_gateway_method_response" "status_200" {
  rest_api_id = var.api_gateway_id
  resource_id = aws_api_gateway_resource.parameter.id
  http_method = aws_api_gateway_method.get.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin" = true
  }

  response_models = {
    "application/json" = "Empty"
  }
}

# CORS - OPTIONS method (optional)
resource "aws_api_gateway_method" "options" {
  count = var.enable_cors ? 1 : 0

  rest_api_id   = var.api_gateway_id
  resource_id   = aws_api_gateway_resource.parameter.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "options" {
  count = var.enable_cors ? 1 : 0

  rest_api_id = var.api_gateway_id
  resource_id = aws_api_gateway_resource.parameter.id
  http_method = aws_api_gateway_method.options[0].http_method
  type        = "MOCK"

  request_templates = {
    "application/json" = jsonencode({
      statusCode = 200
    })
  }
}

resource "aws_api_gateway_method_response" "options" {
  count = var.enable_cors ? 1 : 0

  rest_api_id = var.api_gateway_id
  resource_id = aws_api_gateway_resource.parameter.id
  http_method = aws_api_gateway_method.options[0].http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "options" {
  count = var.enable_cors ? 1 : 0

  rest_api_id = var.api_gateway_id
  resource_id = aws_api_gateway_resource.parameter.id
  http_method = aws_api_gateway_method.options[0].http_method
  status_code = aws_api_gateway_method_response.options[0].status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'GET,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin"  = "'*'"
  }

  depends_on = [aws_api_gateway_integration.options]
}

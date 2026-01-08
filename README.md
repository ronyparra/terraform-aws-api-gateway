# Terraform AWS API Gateway

Este módulo crea un API Gateway v2 HTTP con soporte para autenticación JWT, dominios personalizados y rutas que se conectan a funciones Lambda.

## Módulo Principal

### Inputs

| Name           | Type         | Description                              | Required |
| -------------- | ------------ | ---------------------------------------- | -------- |
| name           | string       | API Gateway name                         | yes      |
| stage_name     | string       | API Gateway Stage                        | yes      |
| protocol_type  | string       | Protocol type (default: "HTTP")         | no       |
| jwt_authorizer | object       | [JWT Authorizer Object](#jwt-authorizer) | no       |
| custom_domain  | object       | [Custom Domain Object](#custom-domain)   | no       |
| common_tags    | map(string)  | Common tags                              | yes      |

### JWT Authorizer

| Name     | Type         | Description     | Required |
| -------- | ------------ | --------------- | -------- |
| name     | string       | Authorizer name | yes      |
| type     | string       | Authorizer type | yes      |
| audience | list(string) | Audience list   | yes      |
| issuer   | string       | Issuer          | yes      |



### Custom Domain

| Name            | Type   | Description                                               | Required |
| --------------- | ------ | --------------------------------------------------------- | -------- |
| name            | string | Domain name                                               | yes      |
| certificate_arn | string | ACM Certificate ARN                                       | yes      |
| endpoint_type   | string | Endpoint type for API Gateway **(Valid value: REGIONAL)** | yes      |
| security_policy | string | Certificate protocol                                      | yes      |


### Outputs

| Name                           | Type         | Description                    |
| ------------------------------ | ------------ | ------------------------------ |
| api_endpoint                   | string       | The API endpoint URL           |
| api_name                       | string       | The API Gateway name           |
| api_gateway_id                 | string       | The API Gateway ID             |
| api_gateway_api_full_endpoint  | string       | The API Gateway full endpoint  |
| api_gateway_execution_arn      | string       | The API Gateway execution ARN  |
| api_gateway_authorizer_ids     | list(string) | The API Gateway authorizer IDs |

## Submódulo function-route

Este submódulo permite agregar rutas y integraciones con funciones Lambda a un API Gateway existente.

### Inputs

| Name           | Type         | Description                  | Required |
| -------------- | ------------ | ---------------------------- | -------- |
| api_gateway_id | string       | API Gateway ID               | yes      |
| routes         | list(object) | [List of routes](#routes-1)  | yes      |
| authorizer_id  | string       | Authorizer ID                | no       |
| common_tags    | map(string)  | Common tags                  | yes      |

### Routes

| Name               | Type             | Description                  | Required |
| ------------------ | ---------------- | ---------------------------- | -------- |
| path               | string           | Path to server requests      | yes      |
| method             | string           | HTTP method to serve request | yes      |
| authorization_type | optional(string) | Authorization type           | no       |
| function_name      | string           | Lambda function name         | yes      |
| function_qualifier | optional(string) | Lambda function qualifier    | no       |

### Outputs

| Name                   | Type         | Description                   |
| ---------------------- | ------------ | ----------------------------- |
| route_ids              | list(string) | The API Gateway route IDs     |
| integration_ids        | list(string) | The API Gateway integration IDs |
| lambda_permission_ids  | list(string) | The Lambda permission IDs     |

## Uso

### Módulo principal solamente

```hcl
module "api_gateway" {
  source = "path/to/terraform-aws-api-gateway"
  
  name        = "my-api"
  stage_name  = "prod"
  common_tags = {
    Environment = "production"
    Project     = "my-project"
  }
  
  jwt_authorizer = {
    name     = "jwt-auth"
    type     = "JWT"
    audience = ["api.example.com"]
    issuer   = "https://auth.example.com"
  }
  
  custom_domain = {
    name            = "api.example.com"
    certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/..."
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }
}
```

### Con submódulo function-route

```hcl
module "api_gateway" {
  source = "path/to/terraform-aws-api-gateway"
  
  name        = "my-api"
  stage_name  = "prod"
  common_tags = {
    Environment = "production"
    Project     = "my-project"
  }
}

module "api_routes" {
  source = "path/to/terraform-aws-api-gateway//function-route"
  
  api_gateway_id = module.api_gateway.api_gateway_id
  authorizer_id  = module.api_gateway.api_gateway_authorizer_ids[0]
  
  routes = [
    {
      path               = "/users"
      method             = "GET"
      authorization_type = "JWT"
      function_name      = "my-users-function"
    },
    {
      path               = "/users/{id}"
      method             = "POST"
      authorization_type = "JWT"
      function_name      = "my-user-update-function"
      function_qualifier = "prod"
    }
  ]
  
  common_tags = {
    Environment = "production"
    Project     = "my-project"
  }
}
```

## Submódulo dynamodb-route

Este submódulo crea un **API Gateway REST completo** con integración directa a DynamoDB GetItem, incluyendo API Key y Usage Plan. Ideal cuando necesitas un API separado para consultas simples a DynamoDB.

### Características

- **API Gateway REST completo**: Crea todo el API desde cero
- **Read-Only**: Solo operación GetItem de DynamoDB
- **API Key**: Incluye API Key y Usage Plan automáticamente
- **CORS**: Soporte CORS habilitado por defecto
- **Sin Lambda**: Integración directa, menor latencia y costo

### Inputs

| Name                        | Type        | Description                                   | Required | Default                          |
| --------------------------- | ----------- | --------------------------------------------- | -------- | -------------------------------- |
| api_name                    | string      | REST API Gateway name                         | yes      |                                  |
| api_description             | string      | REST API Gateway description                  | no       | "REST API with DynamoDB integration" |
| stage_name                  | string      | API Gateway stage name                        | yes      |                                  |
| name_prefix                 | string      | Prefix for resource names                     | yes      |                                  |
| resource_path               | string      | Resource path (e.g., 'status')                | yes      |                                  |
| path_parameter_name         | string      | Path parameter name (e.g., 'jobId')           | no       | "id"                             |
| dynamodb_table_name         | string      | DynamoDB table name                           | yes      |                                  |
| dynamodb_table_arn          | string      | DynamoDB table ARN                            | yes      |                                  |
| dynamodb_partition_key_name | string      | DynamoDB partition key name                   | yes      |                                  |
| enable_cors                 | bool        | Enable CORS (OPTIONS method)                  | no       | true                             |
| response_template           | string      | Custom VTL response template (null = default) | no       | null                             |
| common_tags                 | map(string) | Common tags                                   | no       | {}                               |

### Outputs

| Name              | Type   | Description                           |
| ----------------- | ------ | ------------------------------------- |
| api_id            | string | REST API Gateway ID                   |
| api_name          | string | REST API Gateway name                 |
| api_endpoint      | string | API Gateway invoke URL                |
| api_execution_arn | string | API Gateway execution ARN             |
| stage_name        | string | API Gateway stage name                |
| api_key_id        | string | API Key ID                            |
| api_key_value     | string | API Key value (sensitive)             |
| usage_plan_id     | string | Usage Plan ID                         |
| endpoint_url      | string | Full endpoint URL                     |
| iam_role_arn      | string | IAM Role ARN for DynamoDB access      |

### Uso

```hcl
module "job_status_api" {
  source = "git::https://github.com/ronyparra/terraform-aws-api-gateway.git//dynamodb-route?ref=feature/dynamodb-integration"

  api_name        = "my-app-status-api"
  api_description = "Job status query API"
  stage_name      = "prod"

  name_prefix                 = "my-app"
  resource_path               = "status"
  path_parameter_name         = "jobId"
  dynamodb_table_name         = "my-jobs-table"
  dynamodb_table_arn          = "arn:aws:dynamodb:us-west-2:123456789012:table/my-jobs-table"
  dynamodb_partition_key_name = "job_id"

  enable_cors = true

  common_tags = {
    Environment = "production"
    Project     = "my-project"
  }
}

# Get API Key value
output "api_key" {
  value     = module.job_status_api.api_key_value
  sensitive = true
}
```

Esto crea:
- REST API Gateway: `https://<api-id>.execute-api.<region>.amazonaws.com/prod`
- Endpoint: `GET /status/{jobId}`
- API Key para autenticación
- Integración directa con DynamoDB
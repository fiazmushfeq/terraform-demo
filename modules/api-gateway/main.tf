locals {
  api_name = "${var.project_name}-${var.environment}-api"

  common_tags = merge(var.tags, {
    Name   = local.api_name
    Module = "api-gateway"
  })

  # Extract unique path parts from route keys (e.g., "items-get" -> "items")
  unique_paths = toset([for key, _ in var.lambda_routes : split("-", key)[0]])
}

# --- REST API ---

resource "aws_api_gateway_rest_api" "this" {
  name        = local.api_name
  description = var.description

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  tags = local.common_tags
}

# --- Cognito Authorizer ---

resource "aws_api_gateway_authorizer" "cognito" {
  name            = "${local.api_name}-cognito-auth"
  rest_api_id     = aws_api_gateway_rest_api.this.id
  type            = "COGNITO_USER_POOLS"
  provider_arns   = var.cognito_user_pool_arns
  identity_source = "method.request.header.Authorization"
}

# --- Resources (one per unique path) ---

resource "aws_api_gateway_resource" "paths" {
  for_each = local.unique_paths

  rest_api_id = aws_api_gateway_rest_api.this.id
  parent_id   = aws_api_gateway_rest_api.this.root_resource_id
  path_part   = each.value
}

# --- Methods (one per route) ---

resource "aws_api_gateway_method" "routes" {
  for_each = var.lambda_routes

  rest_api_id   = aws_api_gateway_rest_api.this.id
  resource_id   = aws_api_gateway_resource.paths[split("-", each.key)[0]].id
  http_method   = each.value.http_method
  authorization = each.value.authorization
  authorizer_id = each.value.authorization == "COGNITO_USER_POOLS" ? aws_api_gateway_authorizer.cognito.id : null
}

# --- Integrations ---

resource "aws_api_gateway_integration" "routes" {
  for_each = var.lambda_routes

  rest_api_id             = aws_api_gateway_rest_api.this.id
  resource_id             = aws_api_gateway_resource.paths[split("-", each.key)[0]].id
  http_method             = aws_api_gateway_method.routes[each.key].http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = each.value.invoke_arn
}

# --- Lambda Permissions ---

resource "aws_lambda_permission" "apigw" {
  for_each = var.lambda_routes

  statement_id  = "AllowAPIGateway-${each.key}"
  action        = "lambda:InvokeFunction"
  function_name = each.value.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.this.execution_arn}/*/*"
}

# --- Deployment & Stage ---

resource "aws_api_gateway_deployment" "this" {
  rest_api_id = aws_api_gateway_rest_api.this.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.paths,
      aws_api_gateway_method.routes,
      aws_api_gateway_integration.routes,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    aws_api_gateway_integration.routes,
  ]
}

resource "aws_api_gateway_stage" "this" {
  deployment_id = aws_api_gateway_deployment.this.id
  rest_api_id   = aws_api_gateway_rest_api.this.id
  stage_name    = var.environment

  tags = local.common_tags
}

resource "aws_api_gateway_method_settings" "all" {
  rest_api_id = aws_api_gateway_rest_api.this.id
  stage_name  = aws_api_gateway_stage.this.stage_name
  method_path = "*/*"

  settings {
    throttling_burst_limit = 50
    throttling_rate_limit  = 100
  }
}

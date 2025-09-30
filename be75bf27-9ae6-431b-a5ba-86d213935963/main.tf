resource "aws_lambda_function" "api_lambda" {
filename         = "path/to/lambda/code.zip"
function_name    = "api-lambda"
role             = aws_iam_role.lambda_role.arn
handler          = "index.handler"
runtime          = "nodejs14.x"
timeout          = 200
memory_size      = 128

environment {
variables = {
ENVIRONMENT = var.environment
}
}

tags = {
Name = "API Lambda Function"
}
}

resource "aws_api_gateway_rest_api" "api" {
name        = "API-Gateway"
description = "Serverless API"
}

resource "aws_api_gateway_resource" "api_resource" {
rest_api_id = aws_api_gateway_rest_api.api.id
parent_id   = aws_api_gateway_rest_api.api.root_resource_id
path_part   = "api"
}

resource "aws_api_gateway_method" "api_method" {
rest_api_id   = aws_api_gateway_rest_api.api.id
resource_id   = aws_api_gateway_resource.api_resource.id
http_method   = "ANY"
authorization = "NONE"
}

resource "aws_api_gateway_integration" "api_integration" {
rest_api_id             = aws_api_gateway_rest_api.api.id
resource_id             = aws_api_gateway_resource.api_resource.id
http_method             = aws_api_gateway_method.api_method.http_method
integration_http_method = "POST"
type                    = "AWS_PROXY"
uri                     = aws_lambda_function.api_lambda.invoke_arn
}

resource "aws_api_gateway_deployment" "api_deployment" {
rest_api_id = aws_api_gateway_rest_api.api.id
triggers = {
redeployment = sha256(jsonencode([
aws_api_gateway_resource.api_resource.id,
aws_api_gateway_method.api_method.id,
aws_api_gateway_integration.api_integration.id
]))
}
lifecycle {
create_before_destroy = true
}
}

resource "aws_api_gateway_stage" "api_stage" {
deployment_id = aws_api_gateway_deployment.api_deployment.id
rest_api_id    = aws_api_gateway_rest_api.api.id
stage_name     = var.environment
}

resource "aws_iam_role" "lambda_role" {
name = "lambda-role"

assume_role_policy = <<-EOF
{
"Version": "2012-10-17",
"Statement": [
{
"Effect": "Allow",
"Principal": {
"Service": "lambda.amazonaws.com"
},
"Action": "sts:AssumeRole"
}
]
}
EOF
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
role       = aws_iam_role.lambda_role.name
}
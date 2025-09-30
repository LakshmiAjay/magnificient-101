output "api_gateway_url" {
description = "URL of the deployed API Gateway"
value       = aws_api_gateway_stage.api_stage.invoke_url
}

output "lambda_function_name" {
description = "Name of the deployed Lambda function"
value       = aws_lambda_function.api_lambda.function_name
}
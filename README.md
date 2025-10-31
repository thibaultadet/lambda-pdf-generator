# Lambda PDF Generator (Node.js + Puppeteer)

Converts an HTML string to PDF using `puppeteer-core` and `@sparticuz/chromium` on AWS Lambda. Deployed with Terraform. Intended for direct invocation from a Rails app.

## Requirements

- Node.js 20+
- Terraform 1.5+
- AWS credentials configured (profile or env vars)

## Install

```bash
cd lambda-pdf-generator
bun install
```

## Deploy (Terraform)

```bash
cd terraform
terraform init
terraform apply -auto-approve \
  -var "aws_region=eu-west-3" \
  -var "function_name=pdf-generator"
```

Outputs include the function name and ARN.

## Handler

- File: `src/index.js`
- Handler: `src/index.handler`
- Payload (Direct invoke):

```json
{ "html": "<html><body>Hello</body></html>", "pdfOptions": { "format": "A4" } }
```

- Response:

```json
{ "ok": true, "contentType": "application/pdf", "pdf": "<base64>" }
```

## Notes

- Runtime: Node.js 20.x, x86_64 architecture
- Memory: 2048 MB (adjust in Terraform var `memory_size`)
- Timeout: 30s (adjust in Terraform var `timeout`)
- No VPC required unless HTML loads private assets.

## Rails Integration (example)

Gemfile:

```ruby
gem 'aws-sdk-lambda'
```

Service example:

```ruby
require 'aws-sdk-lambda'

class LambdaPdfGenerator
  def initialize(function_name: ENV.fetch('PDF_LAMBDA_FUNCTION', 'pdf-generator'))
    @client = Aws::Lambda::Client.new
    @function_name = function_name
  end

  def generate(html)
    payload = { html: html }.to_json
    resp = @client.invoke(function_name: @function_name, payload: payload)
    body = JSON.parse(resp.payload.string)
    raise(body['error'] || 'Lambda error') unless body['ok']
    Base64.decode64(body['pdf'])
  end
end
```

## Local test (simple)

```bash
node -e "(async()=>{const h=await import('./src/index.js');const r=await h.handler({html:'<html><body>Test</body></html>'});console.log(r.ok, r.error||r.pdf.slice(0,40));})();"
```

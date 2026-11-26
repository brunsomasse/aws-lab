#!/usr/bin/env bash
set -euo pipefail

cd ~/aws-lab/apps/abs-web-app
zip -r ~/aws-lab/abs-web-app.zip index.js index.html package.json run.sh

aws s3 sync . s3://abs-bucket-eu-north-1/abs-web-app/ --delete --region eu-north-1
aws lambda update-function-code \
  --function-name abs-web-function \
  --zip-file fileb://~/aws-lab/abs-web-app.zip \
  --region eu-north-1

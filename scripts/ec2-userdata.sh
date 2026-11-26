#!/bin/bash
dnf update -y
dnf install -y nginx docker awscli
systemctl enable --now nginx docker
usermod -aG docker ec2-user

aws s3 cp "s3://abs-bucket-eu-north-1/ABS Logo.webp" /usr/share/nginx/html/logo.webp --region eu-north-1

TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600" -s)
INSTANCE_ID=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" -s http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" -s http://169.254.169.254/latest/meta-data/placement/availability-zone)
PUBLIC_IP=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" -s http://169.254.169.254/latest/meta-data/public-ipv4)

cat <<HTML > /usr/share/nginx/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>ABS EC2 Lab — eu-north-1</title>
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; background: #0f172a; color: #f8fafc; display: flex; justify-content: center; align-items: center; min-height: 100vh; margin: 0; }
    .card { background: #1e293b; border: 1px solid #334155; border-radius: 16px; padding: 2.25rem; max-width: 480px; width: 90%; box-shadow: 0 20px 40px rgba(0,0,0,0.45); }
    .header { display: flex; align-items: center; gap: 1rem; margin-bottom: 1.25rem; border-bottom: 1px solid #334155; padding-bottom: 1.25rem; }
    .logo { width: 64px; height: 64px; object-fit: cover; border-radius: 12px; border: 1px solid #334155; }
    .badge { display: inline-block; background: rgba(16, 185, 129, 0.15); color: #34d399; border: 1px solid rgba(16, 185, 129, 0.35); font-size: 0.75rem; font-weight: 600; padding: 0.2rem 0.6rem; border-radius: 999px; margin-top: 0.25rem; }
    h1 { color: #f8fafc; font-size: 1.35rem; margin: 0; }
    p { margin: 0.65rem 0; color: #cbd5e1; font-size: 0.95rem; }
    strong { color: #f8fafc; }
    code { background: #0f172a; padding: 0.2rem 0.5rem; border-radius: 6px; color: #38bdf8; font-size: 0.88rem; }
  </style>
</head>
<body>
  <div class="card">
    <div class="header">
      <img src="/logo.webp" alt="ABS Lab Logo" class="logo" />
      <div>
        <h1>ABS EC2 Cloud Host</h1>
        <span class="badge">● Online · eu-north-1</span>
      </div>
    </div>
    <p><strong>Owner:</strong> Ayetobi Brun Somasse</p>
    <p><strong>Instance ID:</strong> <code>$INSTANCE_ID</code></p>
    <p><strong>Public IPv4:</strong> <code>$PUBLIC_IP</code></p>
    <p><strong>Availability Zone:</strong> <code>$AZ</code></p>
    <p><strong>Source Bucket:</strong> <code>s3://abs-bucket-eu-north-1/ABS Logo.webp</code></p>
  </div>
</body>
</html>
HTML

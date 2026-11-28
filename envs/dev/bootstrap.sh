#!/bin/bash
apt-get update -y && apt-get install -y nginx awscli curl 
curl -fsSl -o /tmp/amazon-ssm-agent.deb https://s3.us-east-1.amazonaws.com/amazon-ssm-us-east-1/latest/debian_amd64/amazon-ssm-agent.deb
dpkg -i /tmp/amazon-ssm-agent.deb
systemctl enable --now amazon-ssm-agent
mkdir -p /etc/medilab
echo "db_password=$(aws ssm get-parameter --region us-east-1 --name /medilab/dev/db_password --with-decryption --query Parameter.Value --output text)" > /etc/medilab/app.conf
chmod 0640 /etc/medilab/app.conf
echo " <h1>medilab</h1><p>$(hostname)</p>" >/var/www/html/index.html
systemctl enable --now nginx

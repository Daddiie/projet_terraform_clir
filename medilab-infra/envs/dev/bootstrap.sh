#!/bin/bash
apt-get update -y && apt-get install -y nginx
echo " <h1>medilab - $(hostname)</h1>" >/var/www/html/index.html
systmctl enable --now nginx

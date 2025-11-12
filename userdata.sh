#!/bin/bash
# ===============================
# User Data Script for Web Server
# ===============================

# Update system packages
sudo apt update -y

# Install Apache
sudo apt install -y apache2

# Enable and start Apache service
sudo systemctl enable apache2
sudo systemctl start apache2

# Create a simple index.html page
echo "<h1>Welcome to Terraform ASG Web Server</h1>
<p>Instance Hostname: $(hostname)</p>
<p>Private IP: $(hostname -I)</p>" | sudo tee /var/www/html/index.html

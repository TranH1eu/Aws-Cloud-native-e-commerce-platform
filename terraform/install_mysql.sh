#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

sudo apt update -y
sudo apt install -y mysql-client

sudo apt install -y git

sudo mkdir -p /ecommerce
cd /ecommerce

sudo git clone https://tth07112003:glpat-TJWbms3_ZWY9N-KWXKIgrWM6MQpvOjEKdTpweXlvOA8.01.171r6ymsl@gitlab.com/shopnow-hidevops/ecommerce/dtb.git


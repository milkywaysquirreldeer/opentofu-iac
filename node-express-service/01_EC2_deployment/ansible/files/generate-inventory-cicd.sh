#!/usr/bin/env bash

inventory_dir="${HOME}/ansible"
inventory_file="${inventory_dir}/inventory"

EC2_HOST=$opentofu_ec2_dns

echo "Creating Ansible inventory in ${inventory_file}."
mkdir -p "${inventory_dir}" && touch "${inventory_file}"
cat <<EOF > "${inventory_file}"
[ec2_host]
${EC2_HOST} ansible_ssh_common_args='-o StrictHostKeyChecking=no'
EOF

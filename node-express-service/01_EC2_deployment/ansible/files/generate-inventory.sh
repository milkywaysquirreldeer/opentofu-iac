#!/usr/bin/env bash

inventory_dir="${HOME}/ansible"
inventory_file="${inventory_dir}/inventory"
iac_basedir=/workspaces/opentofu-iac/node-express-service/01_EC2_deployment/opentofu
tf_output_varname="websvc_ec2_public_dns"

cd "${iac_basedir}"
EC2_HOST=$(tofu output -raw ${tf_output_varname})
export EC2_HOST

if ! [ -d "${inventory_dir}" ] || [ -s "${inventory_file}" ]; then
  echo "Creating Ansible inventory in ${inventory_file}."
  mkdir -p "${inventory_dir}" && touch "${inventory_file}"
  cat <<EOF > "${inventory_file}"
[ec2_host]
${EC2_HOST}
EOF
fi

data "aws_availability_zones" "available" {}

locals {
  azs      = slice(data.aws_availability_zones.available.names, 0, 3)
  az_count = length(local.azs)
}

data "aws_ec2_managed_prefix_list" "instance_connect" {
  name = "com.amazonaws.${var.aws_region}.ec2-instance-connect"
}

resource "aws_vpc" "websvc_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = var.vpc_name
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_internet_gateway" "websvc_igw" {
  vpc_id = aws_vpc.websvc_vpc.id

  tags = {
    Name = "${var.vpc_name}-igw"
  }
}

resource "aws_route_table" "websvc_public_rt" {
  vpc_id = aws_vpc.websvc_vpc.id

  tags = {
    Name = "${var.vpc_name}-public-rt"
  }
}

resource "aws_route" "websvc_default_route" {
  route_table_id         = aws_route_table.websvc_public_rt.id
  gateway_id             = aws_internet_gateway.websvc_igw.id
  destination_cidr_block = "0.0.0.0/0"
}

resource "aws_default_route_table" "websvc_default_rtb" {
  default_route_table_id = aws_vpc.websvc_vpc.default_route_table_id

  tags = {
    Name = "${var.vpc_name}-default-rtb"
  }
}

resource "aws_subnet" "websvc_public_subnet" {
  count                   = local.az_count
  vpc_id                  = aws_vpc.websvc_vpc.id
  availability_zone       = local.azs[count.index]
  cidr_block              = cidrsubnet(aws_vpc.websvc_vpc.cidr_block, 4, count.index)
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.vpc_name}-public-subnet-${local.azs[count.index]}"
  }
}

resource "aws_route_table_association" "websvc_public_rta" {
  count          = local.az_count
  subnet_id      = aws_subnet.websvc_public_subnet[count.index].id
  route_table_id = aws_route_table.websvc_public_rt.id
}

resource "aws_subnet" "websvc_app_subnet" {
  count                   = local.az_count
  vpc_id                  = aws_vpc.websvc_vpc.id
  availability_zone       = local.azs[count.index]
  cidr_block              = cidrsubnet(aws_vpc.websvc_vpc.cidr_block, 4, (local.az_count + count.index))
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.vpc_name}-app-subnet-${local.azs[count.index]}"
  }
}

resource "aws_subnet" "websvc_db_subnet" {
  count                   = local.az_count
  vpc_id                  = aws_vpc.websvc_vpc.id
  availability_zone       = local.azs[count.index]
  cidr_block              = cidrsubnet(aws_vpc.websvc_vpc.cidr_block, 4, ((2 * local.az_count) + count.index))
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.vpc_name}-db-subnet-${local.azs[count.index]}"
  }
}

resource "aws_subnet" "websvc_reserved_subnet" {
  count                   = local.az_count
  vpc_id                  = aws_vpc.websvc_vpc.id
  availability_zone       = local.azs[count.index]
  cidr_block              = cidrsubnet(aws_vpc.websvc_vpc.cidr_block, 4, ((3 * local.az_count) + count.index))
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.vpc_name}-reserved-subnet-${local.azs[count.index]}"
  }
}

module "websvc_web_security_group" {
  source      = "terraform-aws-modules/security-group/aws"
  version     = "v6.0.0"
  name        = "websvcWEB"
  description = "Security group for node service on EC2 instance"
  vpc_id      = aws_vpc.websvc_vpc.id

  ingress_rules = {
    http-ALL = {
      from_port   = var.websvc_port
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "HTTP from ALL"
    }
    ssh-instance-connect-pl = {
      from_port      = 22
      ip_protocol    = "tcp"
      prefix_list_id = data.aws_ec2_managed_prefix_list.instance_connect.id
      description    = "SSH from instance connect prefix list"
    }

    # The permissive ingress rule below is for SSH from a GitHub-hosted Actions
    # runner, whose traffic can originate from any of a large pool of CIDR
    # ranges (see https://api.github.com/meta).
    # In a production environment / private repository, a self-hosted Actions
    # runner could be used to provide a more predictable "deployer" source IP
    # address.
    ssh-from-anywhere = {
      from_port   = 22
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "SSH from ALL"
    }
    all-SG = {
      ip_protocol                  = "-1"
      referenced_security_group_id = "self"
      description                  = "All traffic from members of this SG"
    }
  }

  egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  tags = {
    Name = "websvcWEB"
  }
}

module "iam_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "v6.6.1"

  name = "websvc-instance-role"

  trust_policy_permissions = {
    TrustRoleAndServiceToAssume = {
      actions = [
        "sts:AssumeRole",
      ]
      principals = [{
        type        = "Service"
        identifiers = ["ec2.amazonaws.com"]
      }]
    }
  }

  policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }
}

resource "aws_iam_instance_profile" "websvc" {
  name = "websvc-instance-profile"
  role = module.iam_role.name
}

data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_key_pair" "deployer" {
  key_name   = "deployer-key"
  public_key = var.deployer_ssh_pubkey_ec2
}

resource "aws_launch_template" "websvc" {
  name                   = "websvc"
  instance_type          = "t3.nano"
  image_id               = var.ec2_ami_id
  ebs_optimized          = true
  update_default_version = true
  vpc_security_group_ids = [module.websvc_web_security_group.id]

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      delete_on_termination = true
      volume_size           = 8
      volume_type           = "standard"
    }
  }

  iam_instance_profile {
    name = aws_iam_instance_profile.websvc.name
  }

  # Do NOT use a standalone spot instance in production! 
  instance_market_options {
    market_type = "spot"
  }

  key_name = aws_key_pair.deployer.key_name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }
}

resource "aws_instance" "websvc" {
  subnet_id = aws_subnet.websvc_public_subnet[0].id

  launch_template {
    id = aws_launch_template.websvc.id
  }

  tags = {
    Name = "WEBSVC"
  }
}

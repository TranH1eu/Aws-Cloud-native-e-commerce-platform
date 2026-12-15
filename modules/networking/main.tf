resource "aws_vpc" "three_tier_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "three_tier_vpc"
  }
}

data "aws_availability_zones" "available" {

}

resource "aws_internet_gateway" "three_tier_internet_gateway" {
  vpc_id = aws_vpc.three_tier_vpc.id

  tags = {
    Name = "three_tier_ig"
  }
}

resource "aws_subnet" "three_tier_public_subnets" {
  vpc_id                  = aws_vpc.three_tier_vpc.id
  count                   = var.public_sn_cnt
  cidr_block              = "10.123.${10 + count.index}.0/24"
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name                     = "three_tier_public_subnets_${count.index + 1}"
    "kubernetes.io/role/elb" = "1"
  }
}

resource "aws_route_table" "three_tier_public_rt" {
  vpc_id = aws_vpc.three_tier_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.three_tier_internet_gateway.id
  }
  tags = {
    Name = "three_tier_public_rt"
  }
}

resource "aws_route_table_association" "three_tier_public_asoc" {

  count          = var.public_sn_cnt
  route_table_id = aws_route_table.three_tier_public_rt.id
  subnet_id      = aws_subnet.three_tier_public_subnets[count.index].id
}

resource "aws_eip" "three_tier_ngw" {
  count  = var.public_sn_cnt
  domain = "vpc"
}

resource "aws_nat_gateway" "three_tier_vpc" {
  count         = var.public_sn_cnt
  subnet_id     = aws_subnet.three_tier_public_subnets[count.index].id
  allocation_id = aws_eip.three_tier_ngw[count.index].id
}

resource "aws_subnet" "three_tier_private_subnets" {
  vpc_id                  = aws_vpc.three_tier_vpc.id
  count                   = var.private_sn_cnt
  cidr_block              = "10.123.${20 + count.index}.0/24"
  map_public_ip_on_launch = false
  availability_zone       = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name                         = "three_tier_private_subnets_${count.index + 1}"
    "kubernetes.io/internal-elb" = "1"
  }
}

resource "aws_route_table" "three_tier_private_rt" {
  vpc_id = aws_vpc.three_tier_vpc.id
  count  = var.private_sn_cnt
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.three_tier_vpc[count.index].id
  }
  tags = {
    Name = "three_tier_private_rt"
  }
}

resource "aws_route_table_association" "three_tier_private_asoc" {
  subnet_id      = aws_subnet.three_tier_private_subnets[count.index].id
  count          = var.private_sn_cnt
  route_table_id = aws_route_table.three_tier_private_rt[count.index].id
}

resource "aws_subnet" "three_tier_private_db" {
  vpc_id                  = aws_vpc.three_tier_vpc.id
  count                   = var.private_sn_cnt
  cidr_block              = "10.123.${40 + count.index}.0/24"
  map_public_ip_on_launch = false
  availability_zone       = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "three_tier_private_db_subnets_${count.index + 1}"
  }
}


#SG for bastion host

resource "aws_security_group" "three_tier_basion_sg" {
  name   = "three_tier_sg_bastion"
  vpc_id = aws_vpc.three_tier_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.access_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

#SG for db

resource "aws_security_group" "three_tier_db_sg" {
  name   = "three_tier_sg_db"
  vpc_id = aws_vpc.three_tier_vpc.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.123.20.0/24", "10.123.21.0/24"]
  }
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.three_tier_basion_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_subnet_group" "three_tier_db_subnetgroup" {
  count      = var.db_subnet_group == true ? 1 : 0
  name       = "db_subgroup"
  subnet_ids = [aws_subnet.three_tier_private_db[0].id, aws_subnet.three_tier_private_db[1].id]
  tags = {
    Name = "subgroup_db"
  }
}

resource "aws_security_group_rule" "allow_bastion_to_eks_api" {
  count                    = var.eks_sg_id != null ? 1 : 0
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = var.eks_sg_id
  source_security_group_id = aws_security_group.three_tier_basion_sg.id
}





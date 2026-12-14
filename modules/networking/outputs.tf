output "vpc_id" {
  value = aws_vpc.three_tier_vpc.id
}

output "sb_subnet_group_name" {
  value = aws_db_subnet_group.three_tier_db_subnetgroup.*.name
}

output "rds_db_subnet_group" {
  value = aws_db_subnet_group.three_tier_db_subnetgroup.*.id
}

output "rds_sg" {
  value = aws_security_group.three_tier_db_sg.id
}

output "bastion_sg" {
  value = aws_security_group.three_tier_basion_sg.id
}

output "public_subnets" {
  value = aws_subnet.three_tier_public_subnets.*.id
}

output "private_subnets" {
  value = aws_subnet.three_tier_private_subnets.*.id
}


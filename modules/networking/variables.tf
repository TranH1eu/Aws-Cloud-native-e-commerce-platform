variable "vpc_cidr" {

}
variable "public_sn_cnt" {

}
variable "private_sn_cnt" {

}
variable "access_ip" {

}
variable "db_subnet_group" {
  type    = bool
  default = false
}
variable "eks_sg_id" {
  type    = string
  default = null
}

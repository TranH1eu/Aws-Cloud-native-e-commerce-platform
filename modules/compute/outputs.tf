# Xuất tên của EKS Cluster
output "cluster_name" {
  description = "Tên của cụm EKS"
  value       = aws_eks_cluster.main.name
}

# Xuất Endpoint của EKS Control Plane (dùng cho kubectl kết nối)
output "cluster_endpoint" {
  description = "Endpoint API của cụm EKS"
  value       = aws_eks_cluster.main.endpoint
}

# Xuất CA Certificate của cụm EKS
output "cluster_certificate_authority_data" {
  description = "Chứng chỉ bảo mật của cụm EKS"
  value       = aws_eks_cluster.main.certificate_authority[0].data
}

# Xuất tên của EKS Node Group
output "node_group_name" {
  description = "Tên của EKS Worker Node Group"
  value       = aws_eks_node_group.nodes.node_group_name
}

# Xuất thông tin Bastion Host (nếu cần lấy IP public để SSH)
output "bastion_autoscaling_group_name" {
  description = "Tên ASG của Bastion Host"
  value       = aws_autoscaling_group.three_tier_bastion.name
}

output "eks_cluster_sg_id" {
  description = "id sg của eks tạo ra cho chính cụm main"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

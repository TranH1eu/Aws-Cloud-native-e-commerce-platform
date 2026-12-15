# Three-Tier E-commerce on AWS EKS with Terraform

Infrastructure as code for a three-tier e-commerce app (Frontend, Backend, MySQL) on AWS. Terraform provisions the network, EKS cluster, ECR, RDS and a bastion host; GitLab CI builds images and updates the Kubernetes Deployments.

> Environment: dev (lab sizing).

<!-- 📌 ẢNH 1: Sơ đồ kiến trúc AWS (VPC 3 tầng, EKS, RDS, ECR, bastion, ingress-nginx, Cloudflare, GitLab CI) -->

<figure>
  <img width="1266" height="1005" alt="image" src="https://github.com/user-attachments/assets/3f3c8ba1-5bec-4205-aa70-df4c4b39de3a" />

  <br />
  <p align="center">
    <em>Image 1: Aws terraform architecture</em>
  </p>
  <br />
</figure>
<hr>

## Tech Stack

AWS (VPC, EKS, ECR, RDS MySQL, IAM, EC2 Auto Scaling), Terraform, Kubernetes, Docker, GitLab CI/CD, ingress-nginx, Cloudflare

## What Terraform Creates

| Module | Resources |
|---|---|
| `networking` | VPC, public / private-app / private-db subnets across multiple AZs, Internet Gateway, one NAT Gateway per AZ, route tables, security groups |
| `compute` | EKS cluster (private subnets) with a managed node group, EKS Access Entries, ECR repositories (frontend, backend) with image scanning, bastion host in an Auto Scaling Group, IAM user and policy for GitLab CI |
| `database` | RDS MySQL in the private DB subnet group, reachable only from app subnets and the bastion security group |

The root module wires the three modules together and passes outputs between them.

## Project Structure

<!-- 📌 Chỉnh lại tên thư mục cho đúng với repo của bạn -->
```
.
├── modules/
│   ├── networking/
│   ├── compute/
│   └── database/
└── terraform/            # root module (main.tf, variables.tf, outputs.tf)
```

## Usage

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

Set sensitive values (for example the database password) with environment variables or an untracked `terraform.tfvars`, and do not commit state files or secrets.

```bash
export TF_VAR_db_password="<your-password>"
```

## Deployment Flow

1. `terraform apply` creates the infrastructure.
2. GitLab CI builds the Docker images and pushes them to ECR.
3. GitLab CI runs `kubectl set image` to update the Deployments. Permissions are limited by a dedicated IAM user, an EKS Access Entry and a Kubernetes RBAC role that only allows updating Deployments.
4. Frontend and backend run as Deployment, Service and Ingress, exposed with ingress-nginx and Cloudflare.
5. The database dump is imported into RDS from the bastion host, since RDS sits in a private subnet.

<!-- 📌 ẢNH 2: Kết quả `terraform apply` thành công (Apply complete!) -->

<figure>
  <img width="2559" height="1525" alt="image" src="https://github.com/user-attachments/assets/fc6b1813-3652-453c-872a-6e5c211f4fe7" />

  <br />
  <p align="center">
    <em>Image 2: terraform apply result</em>
  </p>
  <br />
</figure>
<hr>


<!-- 📌 ẢNH 3: AWS Console hoặc `kubectl get nodes` / `kubectl get pods` cho thấy cluster đang chạy -->

<figure>
  <img width="2556" height="1522" alt="image" src="https://github.com/user-attachments/assets/9be7899d-cf7f-4f26-9873-b67833d0b309" />

  <br />
  <p align="center">
    <em>Image 3: eks cluster</em>
  </p>
  <br />
</figure>
<hr>


<!-- 📌 ẢNH 4: GitLab CI pipeline chạy thành công (build, push, deploy) -->

<figure>
  <img width="1916" height="906" alt="image" src="https://github.com/user-attachments/assets/be5bd023-abea-4726-9e44-1b1a69a09127" />

  <br />
  <p align="center">
    <em>Image 3: Gitlab pipeline</em>
  </p>
  <br />
</figure>
<hr>


<!-- 📌 ẢNH 5: Giao diện web frontend truy cập qua domain -->

<figure>
  <img width="1898" height="921" alt="Screenshot 2026-11-26 013717" src="https://github.com/user-attachments/assets/82ca4e2e-412d-4173-94ea-45cceec1daf9" />

  <br />
  <p align="center">
    <em>Image 3: Web UI</em>
  </p>
  <br />
</figure>
<hr>


## Author

**Tran Trung Hieu** - DevOps Engineer
[GitHub](https://github.com/TranH1eu) | tranhieu071103@gmail.com

variable "resource_group_name" {
  description = "Tên Resource Group trên Azure"
  type        = string
  default     = "rg-cka-midterm"
}

variable "location" {
  description = "Region Azure"
  type        = string
  default     = "East Asia"
}

variable "vm_names" {
  description = "Danh sách tên các máy ảo trong cụm Kubernetes"
  type        = list(string)
  default     = ["cp", "worker1", "worker2"]
}

variable "vm_size" {
  description = "Kích thước máy ảo Azure"
  type        = string
  default     = "Standard_B2s_v2"
}

variable "admin_username" {
  description = "Tên user SSH mặc định"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Đường dẫn tới file SSH public key"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

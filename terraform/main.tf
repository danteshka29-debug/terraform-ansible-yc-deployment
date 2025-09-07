# terraform/main.tf

terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.93.0"
    }
  }
}

# --- ПЕРЕМЕННЫЕ ---
variable "yc_token" {
  description = "Yandex.Cloud IAM token"
  type        = string
  sensitive   = true
}
variable "cloud_id" {
  description = "Yandex.Cloud Cloud ID"
  type        = string
}
variable "folder_id" {
  description = "Yandex.Cloud Folder ID"
  type        = string
}
variable "subnet_id" {
  description = "Subnet ID for the VM"
  type        = string
}
variable "public_key" {
  description = "Public SSH key for connecting to the VM"
  type        = string
}

# --- ПРОВАЙДЕР ---
provider "yandex" {
  token     = var.yc_token
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
}

# --- РЕСУРСЫ ---
data "yandex_compute_image" "ubuntu_image" {
  family = "ubuntu-2204-lts"
}

resource "yandex_compute_instance" "web-vm" {
  name        = "web-server-vm"
  platform_id = "standard-v1"
  zone        = "ru-central1-a"

  resources {
    cores  = 2
    memory = 2
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu_image.id
      size     = 10
    }
  }

  network_interface {
    subnet_id = var.subnet_id
    nat       = true
  }

  metadata = {
    user-data = "#cloud-config\nusers:\n  - name: ansible\n    groups: sudo\n    shell: /bin/bash\n    sudo: ['ALL=(ALL) NOPASSWD:ALL']\n    ssh-authorized-keys:\n      - ${var.public_key}"
  }
}

# --- ВЫВОД ---
output "vm_public_ip" {
  value = yandex_compute_instance.web-vm.network_interface.0.nat_ip_address
}
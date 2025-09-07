#!/bin/bash
# Строгость! Прекращать выполнение при любой ошибке.
set -e

# --- Переменные ---
TERRAFORM_DIR="terraform"
ANSIBLE_DIR="ansible"
PRIVATE_KEY_PATH="~/.ssh/id_rsa_ansible"
ANSIBLE_USER="ansible"

# --- Функции для красивого вывода ---
info() {
    echo -e "\033[34m[INFO]\033[0m $1"
}

success() {
    echo -e "\033[32m[SUCCESS]\033[0m $1"
}

error() {
    echo -e "\033[31m[ERROR]\033[0m $1"
    exit 1
}

# --- Шаг 1: Развертывание инфраструктуры с Terraform ---
info "Deploying infrastructure with Terraform..."
cd "$TERRAFORM_DIR"

info "Initializing Terraform..."
# Инициализируем Terraform (только если папка .terraform не существует)
if [ ! -d ".terraform" ]; then
  terraform init
fi

info "Getting Yandex.Cloud IAM token..."
YC_TOKEN=$(yc iam create-token)

info "Applying Terraform configuration..."
terraform apply -auto-approve -var="yc_token=$YC_TOKEN" -var-file="terraform.tfvars"

# --- Шаг 2: Получение IP-адреса и обновление Ansible Inventory ---
info "Updating Ansible inventory..."
VM_IP=$(terraform output -raw vm_public_ip)

if [ -z "$VM_IP" ]; then
    error "Failed to get VM IP address."
fi

cd "../$ANSIBLE_DIR"
sed -i "s/VM_IP/$VM_IP/" inventory.ini

# --- Шаг 3: Ожидание доступности SSH ---
info "Waiting for SSH to be available on $VM_IP..."
until ssh -q -o StrictHostKeyChecking=no -o ConnectTimeout=10 -i "$PRIVATE_KEY_PATH" "$ANSIBLE_USER@$VM_IP" "echo 'SSH is ready'"
do
  echo -n "."
  sleep 5
done
echo "" # Перевод строки после точек
success "SSH is ready."

# --- Шаг 4: Запуск Ansible Playbook ---
info "Running Ansible playbook..."
ansible-playbook -i inventory.ini playbook.yml

# --- Финальный шаг: Возвращаем inventory.ini в исходное состояние ---
sed -i "s/$VM_IP/VM_IP/" inventory.ini
cd ..

success "Deployment complete! Your website should be available at http://$VM_IP"
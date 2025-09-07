# Полный цикл развертывания ВМ с помощью Terraform и Ansible

Этот проект демонстрирует полный цикл автоматического развертывания и настройки виртуальной машины в Yandex.Cloud. Для этого используются **Terraform** в качестве инструмента "Инфраструктура как код" (IaC) и **Ansible** для управления конфигурацией.

## 🚀 Обзор проекта

Основная цель — создать единый скрипт, который выполняет полный конвейер развертывания:
1.  **Создание инфраструктуры:** Конфигурация Terraform создает виртуальную машину в Yandex.Cloud.
2.  **Управление конфигурацией:** Сразу после создания ВМ, на ней автоматически выполняется сценарий Ansible (playbook), который:
    -   Устанавливает Docker.
    -   Скачивает образ веб-приложения из GitHub Container Registry.
    -   Запускает приложение в Docker-контейнере.

## 🛠️ Стек технологий

-   **Terraform:** для декларативного описания и управления облачной инфраструктурой.
-   **Ansible:** для настройки виртуальной машины после ее создания.
-   **Yandex.Cloud:** в качестве облачного провайдера.
-   **Docker:** для контейнеризации веб-приложения.
-   **Bash:** для создания скрипта-оркестратора, который связывает Terraform и Ansible.

## 📋 Предварительные требования

Перед началом убедитесь, что на вашей локальной машине (рекомендуется WSL/Linux) установлены:
-   [Terraform](https://www.terraform.io/downloads.html)
-   [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html)
-   [Yandex.Cloud CLI](https://cloud.yandex.ru/docs/cli/quickstart)
-   [Git](https://git-scm.com/downloads)

Вам также понадобятся:
-   Аккаунт в Yandex.Cloud.
-   Настроенный Yandex.Cloud CLI (через команду `yc init`).
-   Пара SSH-ключей.

## ⚙️ Как использовать

1.  **Клонируйте репозиторий:**
    ```bash
    git clone https://github.com/danteshka29-debug/terraform-ansible-yc-deployment.git
    cd terraform-ansible-yc-deployment
    ```

2.  **Сгенерируйте SSH-ключ:**
    Если у вас его нет, создайте SSH-ключ для Ansible (без пароля).
    ```bash
    ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa_ansible -C "ansible-key"
    ```

3.  **Настройте переменные для Terraform:**
    -   Скопируйте `terraform/terraform.tfvars.example` в новый файл `terraform/terraform.tfvars`.
    -   Заполните `terraform/terraform.tfvars` вашими реальными данными: `cloud_id`, `folder_id`, `subnet_id` и содержимым вашего **публичного** SSH-ключа (`~/.ssh/id_rsa_ansible.pub`).

4.  **Разверните инфраструктуру:**
    Запустите главный скрипт развертывания. Он сделает всё за вас.
    ```bash
    ./deploy.sh
    ```
    В конце выполнения скрипт выведет публичный IP-адрес развернутого веб-сервера.

5.  **Уничтожьте инфраструктуру:**
    Когда закончите, запустите скрипт для удаления всех созданных в облаке ресурсов.
    ```bash
    ./destroy.sh
    ```

## 📂 Структура проекта

.
├── ansible/ # Файлы, относящиеся к Ansible
│ ├── ansible.cfg # Конфигурация Ansible (например, отключение проверки ключей хоста)
│ ├── inventory.ini # Динамический inventory-файл с плейсхолдером
│ └── playbook.yml # Основной playbook для настройки сервера
├── terraform/ # Файлы, относящиеся к Terraform
│ ├── main.tf # Основная конфигурация Terraform
│ └── terraform.tfvars.example # Файл с примерами переменных
├── .gitignore # Файл для исключения секретных данных из Git
├── deploy.sh # Главный скрипт-оркестратор
├── destroy.sh # Скрипт для уничтожения инфраструктуры
└── README.md # Этот файл
#!/bin/bash

set -e

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

CERTS_DIR="./k8s-users-certs"
mkdir -p "$CERTS_DIR"

MINIKUBE_HOME="${MINIKUBE_HOME:-$HOME/.minikube}"
CA_CERT="$MINIKUBE_HOME/ca.crt"
CA_KEY="$MINIKUBE_HOME/ca.key"

check_ca_certs() {
    if [[ ! -f "$CA_CERT" || ! -f "$CA_KEY" ]]; then
        echo -e "${RED}Ошибка: CA сертификаты Minikube не найдены${NC}"
        echo "Убедитесь, что Minikube запущен: minikube start"
        exit 1
    fi
    echo -e "${GREEN}CA сертификаты найдены${NC}"
}

create_user() {
    local USERNAME=$1
    local GROUP=$2
    local DESCRIPTION=$3

    echo -e "\n${YELLOW}=== Создание пользователя: $USERNAME ===${NC}"
    echo "Группа: $GROUP"
    echo "Описание: $DESCRIPTION"

    openssl genrsa -out "$CERTS_DIR/$USERNAME.key" 2048 2>/dev/null
    echo -e "${GREEN}✓ Приватный ключ создан${NC}"

    openssl req -new \
        -key "$CERTS_DIR/$USERNAME.key" \
        -out "$CERTS_DIR/$USERNAME.csr" \
        -subj "/CN=$USERNAME/O=$GROUP" 2>/dev/null
    echo -e "${GREEN}✓ CSR создан${NC}"

    openssl x509 -req \
        -in "$CERTS_DIR/$USERNAME.csr" \
        -CA "$CA_CERT" \
        -CAkey "$CA_KEY" \
        -CAcreateserial \
        -out "$CERTS_DIR/$USERNAME.crt" \
        -days 365 2>/dev/null
    echo -e "${GREEN}✓ Сертификат подписан${NC}"

    kubectl config set-credentials "$USERNAME" \
        --client-certificate="$CERTS_DIR/$USERNAME.crt" \
        --client-key="$CERTS_DIR/$USERNAME.key"
    echo -e "${GREEN}✓ Пользователь добавлен в kubeconfig${NC}"

    local CLUSTER_NAME=$(kubectl config view -o jsonpath='{.clusters[0].name}')
    kubectl config set-context "$USERNAME-context" \
        --cluster="$CLUSTER_NAME" \
        --user="$USERNAME"
    echo -e "${GREEN}✓ Контекст $USERNAME-context создан${NC}"
}

print_summary() {
    echo -e "\n${GREEN}=== Сводка по созданным пользователям ===${NC}"
    echo ""
    echo "Для переключения на пользователя используйте:"
    echo "  kubectl config use-context <username>-context"
    echo ""
    echo "Созданные пользователи:"
    echo "  1. security-admin-user (группа: security-admins)"
    echo "     Контекст: security-admin-user-context"
    echo ""
    echo "  2. devops-user (группа: operators)"
    echo "     Контекст: devops-user-context"
    echo ""
    echo "  3. developer-user (группа: viewers)"
    echo "     Контекст: developer-user-context"
    echo ""
    echo "Сертификаты сохранены в: $CERTS_DIR"
    echo ""
    echo -e "${YELLOW}Важно: После создания пользователей необходимо применить роли и привязки:${NC}"
    echo "  kubectl apply -f 02-roles.yaml"
    echo "  kubectl apply -f 03-rolebindings.yaml"
}

# MAIN

echo -e "${GREEN}=== Создание пользователей Kubernetes для PropDevelopment ===${NC}"
echo ""

command -v openssl >/dev/null 2>&1 || { echo -e "${RED}openssl не установлен${NC}"; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo -e "${RED}kubectl не установлен${NC}"; exit 1; }

check_ca_certs

create_user "security-admin-user" "security-admins" "Команда информационной безопасности"
create_user "devops-user" "operators" "DevOps-инженер"
create_user "developer-user" "viewers" "Разработчик/Поддержка"
print_summary

echo -e "\n${GREEN}=== Скрипт завершен успешно ===${NC}"

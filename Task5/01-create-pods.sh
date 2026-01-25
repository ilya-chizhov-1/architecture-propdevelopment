#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== Создание сервисов для PropDevelopment ===${NC}"
echo ""

command -v kubectl >/dev/null 2>&1 || { echo -e "${RED}kubectl не установлен${NC}"; exit 1; }

echo -e "${YELLOW}Создание пользовательских сервисов...${NC}"

kubectl run front-end-app --image=nginx --labels=role=front-end --expose --port=80
echo -e "${GREEN}✓ front-end-app создан${NC}"

kubectl run back-end-api-app --image=nginx --labels=role=back-end-api --expose --port=80
echo -e "${GREEN}✓ back-end-api-app создан${NC}"

echo ""
echo -e "${YELLOW}Создание административных сервисов...${NC}"

kubectl run admin-front-end-app --image=nginx --labels=role=admin-front-end --expose --port=80
echo -e "${GREEN}✓ admin-front-end-app создан${NC}"

kubectl run admin-back-end-api-app --image=nginx --labels=role=admin-back-end-api --expose --port=80
echo -e "${GREEN}✓ admin-back-end-api-app создан${NC}"

echo ""
echo -e "${GREEN}=== Все сервисы созданы ===${NC}"
echo ""
echo "Проверка подов:"
kubectl get pods -o wide
echo ""
echo "Проверка сервисов:"
kubectl get services
echo ""
echo -e "${YELLOW}Следующий шаг: примените сетевые политики${NC}"
echo "  kubectl apply -f 02-network-policies.yaml"

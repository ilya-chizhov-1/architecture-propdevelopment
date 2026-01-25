### 1. Запуск Minikube с поддержкой NetworkPolicy

```bash
minikube delete  # если уже запущен
minikube start --cni=calico
```

### 2. Создание подов и сервисов

```bash
./01-create-pods.sh
```

### 3. Применение сетевых политик

```bash
kubectl apply -f 02-network-policies.yaml
```

### 4. Проверка созданных ресурсов

```bash
kubectl get pods -o wide
kubectl get services
kubectl get networkpolicies
```

### Тест 1: front-end -> back-end-api (РАЗРЕШЕНО)

```bash
kubectl exec front-end-app -- curl -s --connect-timeout 3 http://back-end-api-app
```

### Тест 2: front-end -> admin-back-end-api (ЗАПРЕЩЕНО)

```bash
kubectl exec front-end-app -- curl -s --connect-timeout 3 http://admin-back-end-api-app
```

### Тест 3: admin-front-end -> admin-back-end-api (РАЗРЕШЕНО)

```bash
kubectl exec admin-front-end-app -- curl -s --connect-timeout 3 http://admin-back-end-api-app
```

### Тест 4: admin-front-end -> back-end-api (ЗАПРЕЩЕНО)

```bash
kubectl exec admin-front-end-app -- curl -s --connect-timeout 3 http://back-end-api-app
```

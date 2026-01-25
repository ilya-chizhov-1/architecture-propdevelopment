#### 1. minikube start

#### 2 ./01-users.sh

#### 3 kubectl apply -f 02-roles.yaml

#### 4 kubectl apply -f 03-rolebindings.yaml

### 5. Проверьте права пользователей:

#### Переключиться на security-admin

kubectl config use-context security-admin-user-context
kubectl get secrets

#### Переключиться на devops

kubectl config use-context devops-user-context
kubectl get deployments
kubectl get secrets

#### Переключиться на developer

kubectl config use-context developer-user-context

kubectl get pods

kubectl delete pod xxx

##### 6. Вернуться к admin контексту:

kubectl config use-context minikube

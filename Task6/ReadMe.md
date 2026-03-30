## Запуск minikube с аудитом

Запуск с монтированием

```
minikube start --mount --mount-string "./minikube-logs/:/var/audit" --extra-config=apiserver.audit-policy-file=/etc/ssl/certs/audit-policy.yaml   --extra-config=apiserver.audit-log-path=/var/audit/audit.log
```

не работает в том смысле, что audit.log не появляется, хотя папка смонтироана (minikube v1.37.0 on Ubuntu 24.04).
Использовал подход с /etc/ssl/certs.

1. mkdir -p ~/.minikube/files/etc/ssl/certs
2. Исправили audit-policy.yaml из урока. Миникуб ее не принимал и она не содержала правил для аудита RBAC почему-то. Исправленная политика включена в репозиторий для сдачи.
3. Положили audit-policy.yaml в ~/.minikube/files/etc/ssl/certs/audit-policy.yaml
4. minikube start    --extra-config=apiserver.audit-policy-file=/etc/ssl/certs/audit-policy.yaml   --extra-config=apiserver.audit-log-path=-

## Работа с audit
1. Запускаем simulate-incident.sh (из урока)
2. Получаем audit.log:
kubectl logs kube-apiserver-minikube -n kube-system | grep audit.k8s.io/v1 > audit.log
3. audit=extract.json получен запуском suspect.sh


#! /bin/bash

#убираем gatekeeper, если установлен.
kubectl delete -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml

#создаем namespace c PodSecurity restricted


kubectl apply -f 01-create-namespace.yaml
echo "Тестирование insecure..."
 #Пытаемся применить небезопасные манифесты. Ожидаем 3 ошибки
kubectl apply -f insecure-manifests/01-privileged-pod.yaml 
kubectl apply -f insecure-manifests/02-hostpath-pod.yaml 
kubectl apply -f insecure-manifests/03-root-user-pod.yaml 

#Применяем секьюрные манифесты - ошибок быть не должно
echo "Тестирование secure..."
kubectl apply -f secure-manifests/01-secure.yaml 
kubectl apply -f secure-manifests/02-secure.yaml 
kubectl apply -f secure-manifests/03-secure.yaml

#Очистка
echo "Очистка..."
# Сбрасываем PodSecurity в default (privileged)
kubectl label namespace audit-zone --overwrite \
  pod-security.kubernetes.io/enforce=privileged \
  pod-security.kubernetes.io/audit=privileged \
  pod-security.kubernetes.io/warn=privileged
#Удаляем поды
kubectl delete -f secure-manifests/01-secure.yaml 
kubectl delete -f secure-manifests/02-secure.yaml 
kubectl delete -f secure-manifests/03-secure.yaml


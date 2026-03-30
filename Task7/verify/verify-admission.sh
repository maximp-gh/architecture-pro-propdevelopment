#! /bin/bash

#setup OPA gatekeeper
echo "Установка gatekeeper..."
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml


echo "Применение политик..."
#setup OPA constraint templates
kubectl apply -f ./gatekeeper/constraint-templates/privileged.yaml
kubectl apply -f ./gatekeeper/constraint-templates/hostpath.yaml
kubectl apply -f ./gatekeeper/constraint-templates/runasnonroot.yaml
echo "Ожидаем установки templates на сервере, иначе constraints не установятся..."
sleep 20
#setup OPA constraints
kubectl apply -f ./gatekeeper/constraints/privileged.yaml
sleep 1
kubectl apply -f ./gatekeeper/constraints/hostpath.yaml
sleep 1
kubectl apply -f ./gatekeeper/constraints/runasnonroot.yaml
sleep 3

echo "Применяем небезопасные правила..."
# Apply insecure manifests - all should be rejected
kubectl apply -f insecure-manifests/01-privileged-pod.yaml
kubectl apply -f insecure-manifests/02-hostpath-pod.yaml
kubectl apply -f insecure-manifests/03-root-user-pod.yaml

# Apply secure manifests - only 01-secure.yaml is fully ok. 
echo "Применяем безопасные правила..."
kubectl apply -f secure-manifests/01-secure.yaml
kubectl apply -f secure-manifests/02-secure.yaml
kubectl apply -f secure-manifests/03-secure.yaml

####Очистка
echo "Очистка..."
# Delete secure manifests - only 01-secure.yaml is fully ok. 
kubectl delete -f secure-manifests/01-secure.yaml
kubectl delete -f secure-manifests/02-secure.yaml
kubectl delete -f secure-manifests/03-secure.yaml
#Delete OPA constraints
kubectl delete -f ./gatekeeper/constraints/privileged.yaml
kubectl delete -f ./gatekeeper/constraints/hostpath.yaml
kubectl delete -f ./gatekeeper/constraints/runasnonroot.yaml
#Delete OPA constraint templates
kubectl delete -f ./gatekeeper/constraint-templates/privileged.yaml
kubectl delete -f ./gatekeeper/constraint-templates/hostpath.yaml
kubectl delete -f ./gatekeeper/constraint-templates/runasnonroot.yaml
#Delete OPA gatekeeper
kubectl delete -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml


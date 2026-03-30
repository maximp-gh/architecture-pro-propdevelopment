#!/bin/bash

rm audit-extract.json
#kubectl logs kube-apiserver-minikube -n kube-system  --since=100m > audit.log

#
grep secure-ops audit.log | jq 'select(.objectRef.resource=="secrets" and .verb=="get" or .verb=="list")' >> audit-extract.json


#Создание привилегированых ресурсов
#grep audit.k8s.io/v1 audit.log | grep secure-ops | grep privileged | jq 'select(.verb=="create")'  >> audit-extract.json
grep secure-ops audit.log \
| jq 'select(.objectRef.resource=="pods" and .requestObject.spec.containers[].securityContext.privileged==true)' 2> /dev/null >> audit-extract.json 


#Запрещенные запросы
cat audit.log | grep forbidden | jq >> audit-extract.json


#kubectl exec
grep exec\?  audit.log | jq >> audit-extract.json

#kubectl get rolebinding,clusterrolebinding
grep rolebinding NewAudit.log | grep secure-ops | jq >> audit-extract.json
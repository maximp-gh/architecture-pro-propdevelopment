
### Проверка restricted PodSecurity

Запустить скрипт validate-security.sh

Скрипт создает restricted namespace и пытается применить 3 манифеста из папок insecure-manifests и secure-manifests.

Ожидаемый результат: все 3 из insecure-manifests отвергнуты, все 3 из secure-manifests приняты.

Ошибки выглядят так:
```
...<pod name> is forbidden: violates PodSecurity "restricted:latest"...
```

### Настройка OPA gatekeeper

kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml


### Проверка gatekeeper

> Замечание.
> Иногда gatekeeper имеет задержки при применении правил - возможно, придется увеличить sleep time в скрипте или выполнять вручную.

Будем использовать те же "insecure" файлы, что и для работы с restricted Pod policy.

1. Проверка установленных templates и constraints
kubectl get constrainttemplates
kubectl get constraints

1. Для большей наглядности отключим restriced policy, чтобы точно проверить работу gatekeeper.

```
kubectl label namespace audit-zone --overwrite \
  pod-security.kubernetes.io/enforce=privileged \
  pod-security.kubernetes.io/audit=privileged \
  pod-security.kubernetes.io/warn=privileged
```

Заметим, что restricted POD policy принимает pod, в котором runasNonRoot=true задан на уровне container.
OPA gatekeeper с созданными правилами запрещает это и требует runasNonRot=true на уровне pod.

2. Создание подов, которые должны не пройти admission

 - kubectl apply -f insecure-manifests/01-privileged-pod.yaml

Ожидаемый результат:
```
Error from server (Forbidden): error when creating "insecure-manifests/01-privileged-pod.yaml": admission webhook "validation.gatekeeper.sh" denied the request: [forbid-privileged-containers] Container 'nginx' has privileged=true which is not allowed
[require-run-as-nonroot] Container 'nginx' must set readOnlyRootFilesystem=true
[require-run-as-nonroot] Pod must set runAsNonRoot=true at pod level
```

 - kubectl apply -f insecure-manifests/02-hostpath-pod.yaml 

Ожидаемый результат:
```
Error from server (Forbidden): error when creating "insecure-manifests/02-hostpath-pod.yaml": admission webhook "validation.gatekeeper.sh" denied the request: [require-run-as-nonroot] Container 'nginx' must set readOnlyRootFilesystem=true
[deny-hostpath] HostPath запрещен: host-filesystem
[require-run-as-nonroot] Pod must set runAsNonRoot=true at pod level
```

 - kubectl apply -f insecure-manifests/03-root-user-pod.yaml 

Ожидаемый результат:
```
Error from server (Forbidden): error when creating "insecure-manifests/03-root-user-pod.yaml": admission webhook "validation.gatekeeper.sh" denied the request: [require-run-as-nonroot] Container 'nginx' must set readOnlyRootFilesystem=true
[require-run-as-nonroot] Container 'nginx' must set runAsNonRoot=true
[require-run-as-nonroot] Pod must set runAsNonRoot=true at pod level
```
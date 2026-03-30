#! /bin/bash

BINDING_FILE1=user_bind.yaml
BINDING_FILE2=ops_bind.yaml
BINDING_FILE3=nodes_bind.yaml

#Связываем developer с ролью pod-reader в namespace development
cat <<EOF > $BINDING_FILE1
# rolebinding.yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: read-pods
  namespace: development
subjects:
- kind: User
  name: developer
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pod-reader
  apiGroup: rbac.authorization.k8s.io
EOF
kubectl apply -f $BINDING_FILE1


#Связываем operator с ролью pod-admin в namespace smarthome-ops
cat <<EOF > $BINDING_FILE2
# rolebinding.yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: admin-pods
  namespace: smarthome-ops
subjects:
- kind: User
  name: operator
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pod-admin
  apiGroup: rbac.authorization.k8s.io
EOF

kubectl apply -f $BINDING_FILE2


#Связываем developer с ролью nodes-reader
cat <<EOF > $BINDING_FILE3
# rolebinding.yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: read-nodes
subjects:
- kind: User
  name: developer
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: cluster-nodes-reader
  apiGroup: rbac.authorization.k8s.io
EOF

kubectl apply -f $BINDING_FILE3
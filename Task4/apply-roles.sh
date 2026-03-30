#! /bin/bash

#Создаем namespace "development"
cat <<EOF > namespace_dev.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: development
  labels:
    name: development
EOF
kubectl apply -f "namespace_dev.yaml"

#Создаем namespace "smarthome-ops"
cat <<EOF > namespace_ops.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: smarthome-ops
  labels:
    name: smarthome-ops
EOF
kubectl apply -f "namespace_ops.yaml"

#Создаем роль для чтения подов в development
cat <<EOF > reader_role.yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  namespace: development
  name: pod-reader
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list", "watch"]
EOF
kubectl apply -f "reader_role.yaml"

#Создаем роль для управления подами в smarthome-ops
cat <<EOF > writer_role.yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  namespace: smarthome-ops
  name: pod-admin
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["create", "update", "patch"]
EOF
kubectl apply -f "writer_role.yaml"



#Создаем кластерную роль для чтения нод во всем кластере
cat <<EOF > node_reader_role.yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: cluster-nodes-reader
rules:
- apiGroups: [""]
  resources: ["nodes"]
  verbs: ["get", "list", "watch"]
EOF
kubectl apply -f "node_reader_role.yaml"
#! /bin/bash

create_user ()
{
    if [ $# -ne 1 ]
    then
        echo "unexpected number of arguments, use $FUNCNAME username"
        exit 1
    fi
    local USER=$1
    #local GROUP=$2
    local USER_DIR="$HOME/.kube/users/$USER"
    
    echo -e "Создание пользователя: $USER"
    
    # Создание директории для пользователя
    mkdir -p "$USER_DIR"

    #Ключ
    openssl genrsa -out "${USER_DIR}/${USER}.key" 2048

    #csr
    openssl req -new \
        -key "${USER_DIR}/${USER}.key" \
        -out "${USER_DIR}/${USER}.csr" \
        -subj "/CN=${USER}"
    #-subj "/CN=${USER}/O=PropDevelopment"

    #crt
    openssl x509 -req \
        -in "${USER_DIR}/${USER}.csr" \
        -CA ~/.minikube/ca.crt \
        -CAkey ~/.minikube/ca.key \
        -CAcreateserial \
        -out "${USER_DIR}/${USER}.crt" \
        -days 200


    #Установка кредетшиалов для пользователя в k8s.
    kubectl config set-credentials ${USER} \
        --client-certificate=${USER_DIR}/${USER}.crt \
        --client-key=${USER_DIR}/${USER}.key    

    #Set the context for the user
    #kubectl config set-context ${USER}-context \
    #    --cluster=minikube \
    #    --namespace=default \
    #    --user=${USER}
    #
    #kubectl config use-context ${USER}-context
    #
    #kubectl config delete-context ${USER}-context
}

#main

create_user developer
create_user operator

#kubectl config delete-user developer
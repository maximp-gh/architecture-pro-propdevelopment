    #Тестировал без скрипта. Использовал команды ниже.
    #kubectl apply -f non-admin-api-allow.yaml
    #kubectl run test-$RANDOM --rm -i -t --image=alpine -- sh
    -----
    / # wget -qO- --timeout=2 http://apiserver
    
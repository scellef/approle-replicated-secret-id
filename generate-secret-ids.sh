#!/usr/bin/env bash
export VAULT_FORMAT=json

# Get cluster addrs from k8s, if argument passsed; otherwise use existing VAULT_ADDR
if [[ "$1" == "primary" ]] ; then
  primaryAddr="http://$(kubectl get svc primary-vault -o jsonpath='{.spec.clusterIP}'):8200"
  export VAULT_ADDR=$primaryAddr
elif [[ "$1" == "secondary" ]] ; then
  secondaryAddr="http://$(kubectl get svc secondary-vault -o jsonpath='{.spec.clusterIP}'):8200"
  export VAULT_ADDR=$secondaryAddr
fi

declare -a approleMounts=($(vault read -format=json sys/auth | jq -r '.data | to_entries | .[] | select(.value.type=="approle") | .key'))

for mount in ${approleMounts[*]} ; do 
  approleRoles=($(vault list auth/$mount/role | jq -r '.[]'))
  for role in ${approleRoles[*]} ; do
    for i in {1..9} ; do 
      vault write -f auth/$mount/role/$role/secret-id
    done
  done
done

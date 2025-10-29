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

# Get mount UUIDs to look into sys/raw
declare -a approleMounts=($(vault read sys/auth | jq -r '.data.[] | select(.type=="approle") | .uuid'))

for mount in ${approleMounts[*]} ; do 
  unset replicatedRoles localRoles replSecretIDs localSecretIDs # Cleanup vars before each loop

  # Get HMAC'd role names from raw storage, prefix underwhich secret IDs are stored
  declare -a replicatedRoles=($(vault list sys/raw/auth/${mount}/secret_id | jq -r '.[]'))
  declare -a localRoles=($(vault list sys/raw/auth/${mount}/secret_id_local | jq -r '.[]'))

  # Get AppRole mount paths to construct URI
  approlePath=$(vault read sys/auth/ | jq -r ".data | to_entries | .[] | select(.value.uuid==\"$mount\") | .key")
  path="{ \"mount\": \"$approlePath\" }"
  for role in ${replicatedRoles[*]} ; do 
    # Get count of replicated secret IDs under the role
    replSecretIDs="$(vault list sys/raw/auth/${mount}/secret_id/$role | jq '{"replicated": . | length}')"
  done
  for role in ${localRoles[*]} ; do 
    # Get count of local secret IDs under the role
    localSecretIDs="$(vault list sys/raw/auth/${mount}/secret_id_local/$role | jq '{"local": . | length}')"
  done

  # Build JSON object with results where applicable
  result=$(echo $path | jq)
  if [ "$replSecretIDs" ] ; then
    result=$(echo $result | jq ". + $replSecretIDs")
  fi
  if [ "$localSecretIDs" ] ; then
    result=$(echo $result | jq ". + $localSecretIDs")
  fi

  echo $result | jq
done



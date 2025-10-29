#!/usr/bin/env bash

approleMounts=($(vault read -format=json sys/auth  | jq -r '.data | to_entries | .[] | select(.value.type=="approle") | .key'))
for mount in ${approleMounts[*]} ; do 
  vault auth disable $mount
done

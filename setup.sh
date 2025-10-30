#!/usr/bin/env bash

export VAULT_FORMAT="json"
primaryAddr="http://$(kubectl get svc primary-vault -o jsonpath='{.spec.clusterIP}'):8200"
secondaryAddr="http://$(kubectl get svc secondary-vault -o jsonpath='{.spec.clusterIP}'):8200"

# Setup replicated mount with two roles, one with local and replicated secret IDs
export VAULT_ADDR=$primaryAddr
vault auth enable -path=approle-1 approle
vault write auth/approle-1/role/local secret_id_ttl=30s local_secret_ids=true
vault write auth/approle-1/role/replicated secret_id_ttl=30s local_secret_ids=false

# Setup replicated mount with one role with local secret IDs
vault auth enable -path=approle-2 approle
vault write auth/approle-2/role/local secret_id_ttl=30s local_secret_ids=true

# Setup one role with replicated secret IDs
vault auth enable -path=approle-3 approle
vault write auth/approle-3/role/replicated secret_id_ttl=30s local_secret_ids=false

# Setup local mount on the primary cluster with two roles, one specifying
# local secret IDs, one specifying replicated secret IDs
vault auth enable -path=approle-4-primary -local=true approle
vault write auth/approle-4-primary/role/local secret_id_ttl=30s local_secret_ids=true
vault write auth/approle-4-primary/role/replicated secret_id_ttl=30s local_secret_ids=false

# Setup local mount on the secondary cluster with two roles, one specifying
# local secret IDs, one specifying replicated secret IDs
export VAULT_ADDR=$secondaryAddr
vault auth enable -path=approle-4-secondary -local=true approle
vault write auth/approle-4-secondary/role/local secret_id_ttl=30s local_secret_ids=true
vault write auth/approle-4-secondary/role/replicated secret_id_ttl=30s local_secret_ids=false

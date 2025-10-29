#!/usr/bin/env bash

export VAULT_FORMAT="json"

vault auth enable -path=approle-1 approle
# Setup two roles, one with local and replicated secret IDs
vault write auth/approle-1/role/local secret_id_ttl=30s local_secret_ids=true
vault write auth/approle-1/role/replicated secret_id_ttl=30s local_secret_ids=false

# Setup one role with local secret IDs
vault auth enable -path=approle-2 approle
vault write auth/approle-2/role/local secret_id_ttl=30s local_secret_ids=true

# Setup one role with replicated secret IDs
vault auth enable -path=approle-3 approle
vault write auth/approle-3/role/replicated secret_id_ttl=30s local_secret_ids=false

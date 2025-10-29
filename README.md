This demo has some helper scripts for setting up multiple AppRole mounts, one
with two roles with replicated and local secret IDs respectively, one with just
replicated secret IDs, and one with just local secret IDs.  The
`generate-secret-ids.sh` generates secret IDs in all roles across all
AppRole mounts; the `list-secret-ids.sh` prints a JSON object with the count of
secret IDs per role per mount.

Intended to be run against a set of Performance replication clusters to test
how AppRole tidy runs on primary and secondary clusters.

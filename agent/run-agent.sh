#!/bin/bash
set -euo pipefail

PUPPET=/opt/puppetlabs/bin/puppet

"$PUPPET" config set server "${PUPPET_SERVER:-puppet}" --section main
"$PUPPET" config set certname "${PUPPET_CERTNAME:-client190}" --section main
"$PUPPET" config set runinterval 1800 --section main

if [[ "${PUPPET_ONESHOT:-false}" == "true" ]]; then
  exec "$PUPPET" agent "$@"
fi

while true; do
  if ! "$PUPPET" agent --test --waitforcert 60; then
    echo "Puppet Agent run failed; retrying in 5 minutes." >&2
  fi
  sleep 300
done

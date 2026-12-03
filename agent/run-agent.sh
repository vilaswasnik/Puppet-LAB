#!/bin/bash
set -e

PUPPET=/opt/puppetlabs/bin/puppet

"$PUPPET" config set server "${PUPPET_SERVER:-puppet}" --section main
"$PUPPET" config set certname "${PUPPET_CERTNAME:-client190}" --section main
"$PUPPET" config set runinterval 1800 --section main

while true; do
  "$PUPPET" agent --test --waitforcert 60 || true
  sleep 300
done

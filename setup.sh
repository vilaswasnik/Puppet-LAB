#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: Docker is required. Install Docker with the Compose plugin, then retry." >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "Error: Docker Compose v2 is required (docker compose)." >&2
  exit 1
fi

docker compose config --quiet
docker compose build client190

# Stop scheduled runs while setup previews the first catalog.
if [[ -n "$(docker compose ps -aq client190)" ]]; then
  docker compose stop client190
fi

docker compose up -d puppet

echo "Waiting for Puppet Server to become healthy..."
container_id=$(docker compose ps -q puppet)
if [[ -z "$container_id" ]]; then
  echo "Error: Puppet Server container was not created." >&2
  exit 1
fi

for _ in $(seq 1 120); do
  health=$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "$container_id")
  if [[ "$health" == "healthy" ]]; then
    break
  fi
  if [[ "$health" == "unhealthy" || "$health" == "exited" ]]; then
    docker compose logs --tail=80 puppet >&2
    echo "Error: Puppet Server did not become healthy (state: $health)." >&2
    exit 1
  fi
  sleep 2
done

if [[ "$health" != "healthy" ]]; then
  docker compose logs --tail=80 puppet >&2
  echo "Error: Timed out waiting for Puppet Server (state: $health)." >&2
  exit 1
fi

docker compose exec -T puppet \
  /opt/puppetlabs/bin/puppet parser validate \
  /etc/puppetlabs/code/environments/production/manifests/site.pp

echo "Previewing the client catalog..."
docker compose run --rm --no-deps -e PUPPET_ONESHOT=true client190 --test --noop

echo "Starting the Puppet Agent to apply the catalog..."
docker compose up -d client190

echo "Waiting for the managed file and package..."
applied=false
for _ in $(seq 1 150); do
  container_id=$(docker compose ps -q client190)
  if [[ -n "$container_id" ]]; then
    container_state=$(docker inspect --format '{{.State.Status}}' "$container_id")
    if [[ "$container_state" == "running" ]] &&
      docker compose exec -T client190 sh -lc \
        'test -f /root/test.yml && rpm -q httpd >/dev/null 2>&1'; then
      applied=true
      break
    fi
    if [[ "$container_state" == "exited" || "$container_state" == "dead" ]]; then
      docker compose logs --tail=80 client190 >&2
      echo "Error: Puppet Agent container stopped before applying the catalog." >&2
      exit 1
    fi
  fi
  sleep 2
done

if [[ "$applied" != "true" ]]; then
  docker compose logs --tail=80 client190 >&2
  echo "Error: Timed out waiting for Puppet to apply the catalog." >&2
  exit 1
fi

docker compose exec -T client190 sh -lc '
  cat /root/test.yml
  stat -c "%U %G %a %n" /root/test.yml
  rpm -q httpd
'

echo "Puppet lab setup complete."

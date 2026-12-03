# Puppet Lab

A local Puppet lab built with Docker Compose. It uses Docker networking, so no
host IP addresses or `/etc/hosts` entries are required.

## Lab

- `puppet`: Puppet Server, reachable by agents as `puppet`
- `client190`: Rocky Linux 9 Puppet agent

The [client manifest](puppet/code/environments/production/manifests/site.pp)
manages `/root/test.yml` and ensures the `httpd` package is installed.

## Start

```bash
./setup.sh
docker compose ps
```

The script builds the agent image, starts Puppet Server, validates the
manifest, previews and applies the catalog, starts the agent, and verifies the
managed file and package. Docker and the Docker Compose v2 plugin are required.
The isolated lab uses certificate autosigning.

To start the stack without running the setup checks, use `make up`.

## Open the Puppet Server endpoint

Puppet Server listens on port `8140`. In VS Code, open the **Ports** tab and
select **Open in Browser** for port `8140`. Use the forwarded URL with
`/status/v1/simple` appended, for example:

```text
https://<forwarded-port-8140-url>/status/v1/simple
```

The status endpoint should return `running`. The forwarded port is private and
requires an authorized GitHub sign-in. Keep it private; do not make the Puppet
API publicly accessible. The server provides an API, not a web dashboard, so
opening the URL without `/status/v1/simple` may return 404. Agents connect to
the server internally as `https://puppet:8140`.

## Validate and apply

```bash
make validate
make preview
make apply
make status
```

`make status` should show `root root 644 /root/test.yml` and an installed
`httpd` package.

## Troubleshooting

```bash
docker compose ps
make logs
make validate
make preview
```

Confirm the Puppet Server container is healthy and port `8140` is forwarded in
VS Code. If the private URL redirects to GitHub sign-in, authenticate with an
account authorized to access this Codespace. A 404 at `/` is expected; check
`/status/v1/simple` instead.

## Inspect logs

```bash
make logs
```

## Reset

```bash
make reset
```

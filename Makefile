.PHONY: up down reset validate preview apply status logs

up:
	docker compose up -d --build

down:
	docker compose down

reset:
	docker compose down -v

validate:
	docker compose exec puppet /opt/puppetlabs/bin/puppet parser validate /etc/puppetlabs/code/environments/production/manifests/site.pp

preview:
	docker compose exec client190 /opt/puppetlabs/bin/puppet agent --test --noop

apply:
	docker compose exec client190 /opt/puppetlabs/bin/puppet agent --test; \
	status=$$?; test $$status -eq 0 -o $$status -eq 2

status:
	docker compose ps
	docker compose exec client190 sh -lc 'cat /root/test.yml 2>/dev/null || true; stat -c "%U %G %a %n" /root/test.yml 2>/dev/null || true; rpm -q httpd 2>/dev/null || true'

logs:
	docker compose logs --tail=100 puppet client190

vStable ?=$(shell curl -L 'https://api.github.com/repos/n8n-io/n8n/releases?per_page=30' | \
        jq -r '.[]| select(.prerelease==false and .draft==false) | .tag_name' | sed 's/^n8n@//' | sort -t. -k1,1n -k2,2n -k3,3n | tail -1)

base  ?=n8nio/n8n:${vStable}
img   ?=itaru2622/n8n:latest
cName ?=n8n

api_url ?=http://changeme-your-n8n-instance:5678/api/v1
api_key ?=changeme-to-real-n8n-api-key-for-authz

# HINT: make createUser u=test1
createUser:
	curl -X POST -L ${api_url}/users -d '[{ "email": "${u}@example.com", "password":"changeme!${u}"}]' -H 'X-N8N-API-KEY: ${api_key}' -H 'content-type: application/json'

build: _resolve_alpine
	#docker build --build-arg base=${base} --build-arg base_alpine=${base_alpine} -t ${img} .
	docker compose build --build-arg base=${base} --build-arg base_alpine=${base_alpine}

start:
	docker compose up -d ${services}

stop:
	docker compose down ${services}

stop-with-clean:
	docker compose down -v

_resolve_alpine: _pull_base
	$(eval base_alpine=$(shell docker inspect ${base} | jq -r '.[].Config.Labels["com.docker.dhi.distro"]' | sed 's/-/:/'))
	@echo "########## base_alpine: ${base_alpine}"
_pull_base:
	-docker pull ${base}
	-sleep 1

echo: _resolve_alpine
	@echo "base: ${base}"
	@echo "base_alpine: ${base_alpine}"

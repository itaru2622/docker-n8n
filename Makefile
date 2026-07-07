base  ?=n8nio/n8n:latest
img   ?=itaru2622/n8n:latest
cName ?=n8n

build: _resolve_alpine
	#docker build --build-arg base=${base} --build-arg base_alpine=${base_alpine} -t ${img} .
	docker compose build --build-arg base=${base} --build-arg base_alpine=${base_alpine}

start:
	docker compose up -d ${services}

stop:
	docker compose down ${services}

stop-with-clean:
	docker compose down -v

_resolve_alpine:
	-docker pull ${base}
	$(eval base_alpine=$(shell docker inspect ${base} | jq -r '.[].Config.Labels["com.docker.dhi.distro"]' | sed 's/-/:/'))
	@echo "########## base_alpine: ${base_alpine}"

echo:
	@echo "base: ${base}"
	@echo "base_alpine: ${base_alpine}"

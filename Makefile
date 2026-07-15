override n8n_ver :=$(if ${n8n_ver},${n8n_ver},$(shell curl -L 'https://api.github.com/repos/n8n-io/n8n/releases?per_page=30' | \
        jq -r '.[]| select(.prerelease==false and .draft==false) | .tag_name' | sed 's/^n8n@//' | sort -t. -k1,1n -k2,2n -k3,3n | tail -1))

override myIP :=$(if ${myIP},${myIP},$(shell ip addr|grep 'inet '|grep -v -e '\.1/' -e 'scope link'|tr -s ' '|awk '{$$1=$$1};1'|cut -d ' ' -f 2|cut -d '/' -f 1| head -1))

N8N_HOST ?=${myIP}

base  ?=n8nio/n8n:${n8n_ver}
img   ?=itaru2622/n8n:${n8n_ver}
cName ?=n8n

#HING: make start_with_build
start-with-build: build start

#HINT: make build                 # for latest stable n8n
#HINT: make build n8n_ver=2.29.10 # for specific n8n_ver
build: _resolve_alpine
	img=${img} docker compose build --build-arg n8n_ver=${n8n_ver} --build-arg base=${base} --build-arg base_alpine=${base_alpine}

#HINT: make start                 # for latest stable n8n
#HINT: make start n8n_ver=2.29.10 # for specific n8n_ver
start:
	img=${img} N8N_HOST=${N8N_HOST} docker compose up -d ${services}

stop:
	img=${img} docker compose down ${services}

stop-with-clean:
	img=${img} docker compose down -v

# resolve alpine version which used by n8n base image.
_resolve_alpine: _pull_base
	$(eval base_alpine=$(shell docker inspect ${base} | jq -r '.[].Config.Labels["com.docker.dhi.distro"]' | sed 's/-/:/'))
	@echo "########## base_alpine: ${base_alpine}"

# needs to pull before docker inspect
_pull_base:
	-docker pull ${base}
	-sleep 1

echo: _resolve_alpine
	@echo "n8n_ver:     ${n8n_ver}"
	@echo "base:        ${base}"
	@echo "base_alpine: ${base_alpine}"
	@echo "img:         ${img}"
	@echo "myIP:        ${myIP}"

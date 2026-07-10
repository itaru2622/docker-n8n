ARG base=n8nio/n8n:latest
ARG base_alpine=alpine:3.24
# base_alpine=$(shell docker inspect ${base} | jq -r '.[].Config.Labels["com.docker.dhi.distro"]' | sed 's/-/:/')

ARG base_alpine
FROM ${base_alpine} AS alpine

ARG base
FROM ${base} AS build

# restore apk
COPY --from=alpine /sbin/apk           /sbin/apk
COPY --from=alpine /usr/lib/libapk.so* /usr/lib/

USER root
RUN npm install pnpm@11

# your build ops


FROM ${base}

# restore apk
COPY --from=build /sbin/apk           /sbin/apk
COPY --from=build /usr/lib/libapk.so* /usr/lib/

USER root
RUN mkdir -p /opt/n8n /data; chown node:node /opt/n8n /data
RUN apk add bash make

USER node

ENV N8N_USER_FOLDER=/opt/n8n
#ENV N8N_RESTRICT_FILE_ACCESS_TO=/data

VOLUME /opt/n8n
VOLUME /data

ARG base
LABEL org.opencontainers.image.base.name=${base}

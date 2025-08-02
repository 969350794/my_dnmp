FROM dev-php8.4.10-fpm-alpine:v1.0

ARG TZ
ARG CONTAINER_PACKAGE_URL

ENV TZ=${TZ}

RUN if [ "${CONTAINER_PACKAGE_URL}" != "" ] ; then sed -i "s/dl-cdn.alpinelinux.org/${CONTAINER_PACKAGE_URL}/g" /etc/apk/repositories ; fi

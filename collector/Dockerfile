FROM alpine:3.22
RUN apk add --no-cache mosquitto-clients mariadb-client mariadb-connector-c jq xxd
COPY collect.sh /collect.sh
ENTRYPOINT ["/bin/sh", "/collect.sh"]

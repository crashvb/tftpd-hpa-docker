FROM crashvb/supervisord:202612301803@sha256:1713e7637c14061539f57d9595b482cbd880a7f243c01bae2a1b7e43e4e013b0 AS builder
RUN docker-apt build-essential git && \
	git clone --depth 1 --branch v1.2 https://github.com/ossobv/syslog2stdout && \
	make -C syslog2stdout syslog2stdout

FROM crashvb/supervisord:202612301803@sha256:1713e7637c14061539f57d9595b482cbd880a7f243c01bae2a1b7e43e4e013b0
ARG org_opencontainers_image_created=undefined
ARG org_opencontainers_image_revision=undefined
LABEL \
	org.opencontainers.image.authors="Richard Davis <crashvb@gmail.com>" \
	org.opencontainers.image.base.digest="sha256:1713e7637c14061539f57d9595b482cbd880a7f243c01bae2a1b7e43e4e013b0" \
	org.opencontainers.image.base.name="crashvb/supervisord:202612301803" \
	org.opencontainers.image.created="${org_opencontainers_image_created}" \
	org.opencontainers.image.description="Image containing HPAs TFTP Server." \
	org.opencontainers.image.licenses="Apache-2.0" \
	org.opencontainers.image.source="https://github.com/crashvb/tftpd-hpa-docker" \
	org.opencontainers.image.revision="${org_opencontainers_image_revision}" \
	org.opencontainers.image.title="crashvb/tftpd-hpa" \
	org.opencontainers.image.url="https://github.com/crashvb/tftpd-hpa-docker"

# Install packages, download files ...
RUN docker-apt tftpd-hpa

COPY --from=builder /syslog2stdout/syslog2stdout /usr/local/bin/

# Configure: tftpd-hpa
ENV TFTP_DIRECTORY=/var/lib/tftpboot TFTP_UNAME=tftp TFTP_GNAME=tftp

# Configure: supervisor
COPY supervisord.tftpd-hpa.conf /etc/supervisor/conf.d/tftpd-hpa.conf

# Configure: entrypoint
COPY entrypoint.tftpd-hpa /etc/entrypoint.d/tftpd-hpa

# Configure: healthcheck
COPY healthcheck.tftpd-hpa /etc/healthcheck.d/tftpd-hpa

EXPOSE 69/udp

VOLUME ${TFTP_DIRECTORY}

FROM python:3.11-slim

# ─────────────────────────────────────────────────────────────────────────────
#  web01 — App web "Acme Cards" vulnerable a SSTI (Server-Side Template Injection)
#  Foothold: SSTI en Jinja2 -> RCE como el usuario 'webdev'.
#  PrivEsc:  binario SUID que llama a 'tar' por PATH relativo -> PATH hijacking.
#  Dual-homed: pata en la red corp (172.16.50.100) -> pivote hacia el dominio.
# ─────────────────────────────────────────────────────────────────────────────

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        gcc libc6-dev \
        iproute2 net-tools procps iputils-ping curl vim-tiny tar \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir flask==3.0.3 gunicorn==22.0.0

# Usuario de la aplicación (bajo privilegio)
RUN useradd -m -s /bin/bash webdev

# Código de la app
COPY app/ /opt/webapp/
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY backup.c /tmp/backup.c

# ── Binario SUID vulnerable a PATH hijacking ──
#    Llama a `tar` SIN ruta absoluta -> se resuelve por PATH.
RUN gcc /tmp/backup.c -o /usr/local/bin/backup \
    && chown root:root /usr/local/bin/backup \
    && chmod 4755 /usr/local/bin/backup \
    && rm /tmp/backup.c

# ── Flags ──
RUN echo 'FLAG-WEB01-USER{ss7i_j1nj4_2_rce_f00th0ld}' > /home/webdev/flag_user.txt \
    && chown webdev:webdev /home/webdev/flag_user.txt \
    && echo 'FLAG-WEB01-ROOT{suid_p4th_h1j4ck_t0_r00t}' > /root/flag.txt \
    && chmod 600 /root/flag.txt

# ── Loot: credenciales de dominio y pista de la red interna ──
RUN mkdir -p /opt/webapp/config \
    && printf '%s\n' \
        '# Configuración de integración con el dominio CORP.LOCAL' \
        '# (cuenta de servicio de la web para consultar el directorio)' \
        'DOMAIN=CORP.LOCAL' \
        'DC_IP=172.16.50.10   # dc01.corp.local' \
        'BIND_USER=svc_web' \
        'BIND_PASS=Webpass123!' \
        '# TODO: mover estas credenciales a un vault. Rotar antes de auditoría.' \
        > /opt/webapp/config/domain.env \
    && chown -R webdev:webdev /opt/webapp/config

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

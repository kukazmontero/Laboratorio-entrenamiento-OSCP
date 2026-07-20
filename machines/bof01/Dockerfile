FROM debian:12-slim

# ─────────────────────────────────────────────────────────────────────────────
#  bof01 — Servicio TCP vulnerable a stack buffer overflow (32-bit) en :9999
#  Compilado sin protecciones (no canary, execstack, no PIE) para practicar
#  la metodología clásica de BOF de la OSCP.
# ─────────────────────────────────────────────────────────────────────────────

ENV DEBIAN_FRONTEND=noninteractive
RUN dpkg --add-architecture i386 \
    && apt-get update && apt-get install -y --no-install-recommends \
        gcc-multilib libc6:i386 libc6-dev-i386 \
        socat procps iproute2 vim-tiny \
    && rm -rf /var/lib/apt/lists/*

# Usuario de servicio (bajo privilegio)
RUN useradd -m -s /bin/bash bofsvc

COPY bofserver.c /tmp/bofserver.c
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

# Compilar 32-bit SIN protecciones
RUN gcc -m32 -fno-stack-protector -z execstack -no-pie \
        /tmp/bofserver.c -o /usr/local/bin/bofserver \
    && rm /tmp/bofserver.c \
    && chmod +x /usr/local/bin/bofserver /usr/local/bin/entrypoint.sh

# Flag (legible por el usuario del servicio, se obtiene tras el BOF)
RUN echo 'FLAG-BOF01{st4ck_0v3rfl0w_jmp_3sp_pwn3d}' > /flag.txt \
    && chmod 644 /flag.txt

# Copia del binario para que el alumno lo analice (misma que corre el servicio)
RUN cp /usr/local/bin/bofserver /srv/bofserver && chmod 644 /srv/bofserver

EXPOSE 9999
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

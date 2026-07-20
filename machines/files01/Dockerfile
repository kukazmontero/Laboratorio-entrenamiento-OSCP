FROM debian:12-slim

# ─────────────────────────────────────────────────────────────────────────────
#  files01 — Servidor de ficheros interno (Samba) + SSH · red corp
#  - Share SMB accesible con las credenciales de dominio (svc_web) que contiene
#    la FLAG-FILES01 y filtra credenciales de otro usuario (movimiento lateral).
#  - SSH: acceso con esas credenciales -> sudo mal configurado (tar) -> root.
# ─────────────────────────────────────────────────────────────────────────────

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        samba smbclient openssh-server sudo \
        procps iproute2 vim-tiny \
    && rm -rf /var/lib/apt/lists/*

# Usuarios (uno para SMB, otro para SSH). Contraseñas coherentes con el dominio.
RUN useradd -m -s /usr/sbin/nologin svc_web \
    && useradd -m -s /bin/bash mrossi \
    && echo 'mrossi:Autumn2023!' | chpasswd

# sudo mal configurado (GTFOBins): mrossi puede ejecutar tar como root
RUN echo 'mrossi ALL=(root) NOPASSWD: /usr/bin/tar' > /etc/sudoers.d/mrossi \
    && chmod 440 /etc/sudoers.d/mrossi

# Share de backups
RUN mkdir -p /srv/backups \
    && printf '%s\n' \
        'Backups corporativos — Acme Corp' \
        '' \
        'FLAG-FILES01{smb_sh4r3_l00t_l4t3r4l_m0v3m3nt}' \
        > /srv/backups/README.txt \
    && printf '%s\n' \
        'Documento de onboarding IT (borrar tras el alta)' \
        '-------------------------------------------------' \
        'Alta de Marco Rossi en el servidor de ficheros:' \
        '  usuario SSH: mrossi' \
        '  password:    Autumn2023!' \
        'Acceso por SSH a files01 (172.16.50.20) para gestionar backups.' \
        > /srv/backups/onboarding-IT.txt \
    && chmod -R 755 /srv/backups

# Flag de root de files01 (bonus)
RUN echo 'FLAG-FILES01-ROOT{sud0_t4r_gtf0b1ns_0n_th3_f1l3_s3rv3r}' > /root/flag.txt \
    && chmod 600 /root/flag.txt

COPY smb.conf /etc/samba/smb.conf
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh \
    && mkdir -p /run/sshd \
    && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config \
    && ssh-keygen -A

EXPOSE 22 139 445
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

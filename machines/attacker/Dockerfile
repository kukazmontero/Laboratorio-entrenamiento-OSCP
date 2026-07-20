FROM kalilinux/kali-rolling

# ─────────────────────────────────────────────────────────────────────────────
#  Máquina atacante para el laboratorio OSCP.
#  Arsenal: enumeración, web, Active Directory, pivoting y desarrollo de exploits.
# ─────────────────────────────────────────────────────────────────────────────

ENV DEBIAN_FRONTEND=noninteractive

# --- Herramientas núcleo (imprescindibles) ---
RUN apt-get update && apt-get install -y --no-install-recommends \
        nmap ncat netcat-traditional curl wget git vim nano less jq \
        python3 python3-pip python3-venv pipx \
        dnsutils iputils-ping iproute2 net-tools \
        proxychains4 openssh-client sshpass \
        gobuster feroxbuster sqlmap whatweb nikto \
        smbclient smbmap ldap-utils krb5-user \
        hydra john hashcat \
        gdb gcc-multilib \
        impacket-scripts netexec evil-winrm \
    && rm -rf /var/lib/apt/lists/*

# --- Herramientas "best effort" (no rompen el build si faltan) ---
RUN apt-get update && (apt-get install -y --no-install-recommends \
        enum4linux enum4linux-ng nbtscan onesixtyone snmp \
        python3-pwntools wordlists seclists dirb || true) \
    && rm -rf /var/lib/apt/lists/*

# --- pwntools (por si el paquete apt no estaba) ---
RUN pip3 install --break-system-packages pwntools 2>/dev/null || true

# --- Descomprimir rockyou ---
RUN if [ -f /usr/share/wordlists/rockyou.txt.gz ]; then gunzip -f /usr/share/wordlists/rockyou.txt.gz; fi || true

# --- chisel (pivoting) ---
RUN mkdir -p /opt/tools \
    && wget -q https://github.com/jpillora/chisel/releases/download/v1.10.1/chisel_1.10.1_linux_amd64.gz -O /tmp/c.gz \
    && gunzip /tmp/c.gz && mv /tmp/c /opt/tools/chisel && chmod +x /opt/tools/chisel \
    && cp /opt/tools/chisel /usr/local/bin/chisel \
    || echo "AVISO: chisel no descargado; usa /opt/tools/get-chisel.sh"

# --- ligolo-ng (pivoting moderno): proxy (atacante) + agent (para subir a la víctima) ---
RUN wget -q https://github.com/nicocha30/ligolo-ng/releases/download/v0.6.2/ligolo-ng_proxy_0.6.2_linux_amd64.tar.gz -O /tmp/lp.tgz \
    && tar -xzf /tmp/lp.tgz -C /opt/tools proxy 2>/dev/null \
    && mv /opt/tools/proxy /opt/tools/ligolo-proxy 2>/dev/null \
    && chmod +x /opt/tools/ligolo-proxy 2>/dev/null || echo "AVISO: ligolo proxy no descargado"
RUN wget -q https://github.com/nicocha30/ligolo-ng/releases/download/v0.6.2/ligolo-ng_agent_0.6.2_linux_amd64.tar.gz -O /tmp/la.tgz \
    && tar -xzf /tmp/la.tgz -C /opt/tools agent 2>/dev/null \
    && mv /opt/tools/agent /opt/tools/ligolo-agent 2>/dev/null \
    && chmod +x /opt/tools/ligolo-agent 2>/dev/null || echo "AVISO: ligolo agent no descargado"

# --- kerbrute (enum/spray Kerberos) ---
RUN wget -q https://github.com/ropnop/kerbrute/releases/download/v1.0.3/kerbrute_linux_amd64 -O /usr/local/bin/kerbrute \
    && chmod +x /usr/local/bin/kerbrute || echo "AVISO: kerbrute no descargado"

# --- GEF para gdb (desarrollo de exploits/BOF) ---
RUN wget -q -O /root/.gdbinit-gef.py https://raw.githubusercontent.com/hugsy/gef/main/gef.py \
    && echo 'source /root/.gdbinit-gef.py' > /root/.gdbinit || echo "AVISO: gef no descargado"

# --- proxychains: SOCKS5 dinámico en 127.0.0.1:1080 ---
RUN sed -i 's/^socks4.*/socks5 127.0.0.1 1080/' /etc/proxychains4.conf \
    && sed -i 's/^#\s*quiet_mode/quiet_mode/' /etc/proxychains4.conf

# --- /etc/hosts del dominio (para Kerberos) ---
RUN printf '%s\n' \
    '172.16.50.10  dc01.corp.local dc01 corp.local CORP.LOCAL' \
    '172.16.50.20  files01.corp.local files01' \
    >> /etc/hosts.oscp

COPY install-extras.sh /opt/install-extras.sh
COPY motd.txt /etc/motd
RUN chmod +x /opt/install-extras.sh \
    && printf '%s\n' \
        'grep -q dc01.corp.local /etc/hosts 2>/dev/null || cat /etc/hosts.oscp >> /etc/hosts 2>/dev/null' \
        'cat /etc/motd 2>/dev/null' \
        >> /root/.bashrc

WORKDIR /root
CMD ["sleep", "infinity"]

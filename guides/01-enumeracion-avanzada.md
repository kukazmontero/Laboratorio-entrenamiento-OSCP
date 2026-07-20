# Guía 01 · Enumeración avanzada

En la OSCP, **la enumeración lo es todo**. Un puerto sin enumerar es una máquina sin comprometer. Esta guía sistematiza cómo barrer la red DMZ del laboratorio y preparar el ataque.

---

## 1. Descubrimiento de hosts

Desde tu Kali (`docker exec -it oscp-attacker bash`):

```bash
ip addr                         # estás en 10.10.20.5
nmap -sn 10.10.20.0/24          # hosts vivos de la DMZ
```
Verás `10.10.20.10` (web01) y `10.10.20.20` (bof01). La red `172.16.50.0/24` (AD) **no aparece**: es interna, la alcanzarás pivotando (Guía 04).

---

## 2. Escaneo de puertos completo

**Nunca** te quedes con los 1000 puertos por defecto. Metodología de dos pasos:

```bash
# Paso 1: barrido rápido de TODOS los puertos
nmap -p- --min-rate=2000 -T4 10.10.20.10 -oG /tmp/web01-ports

# Paso 2: -sV -sC sobre los puertos abiertos encontrados
nmap -p 80 -sV -sC -oN /tmp/web01 10.10.20.10
```

Para bof01:
```bash
nmap -p- --min-rate=2000 10.10.20.20
nmap -p 9999 -sV -sC 10.10.20.20     # servicio "desconocido" en 9999 -> investigar (Track B)
```

Flags esenciales:
```
-p-              todos los puertos          -sV   versión de servicios
--min-rate=2000  velocidad                  -sC   scripts por defecto
-Pn              si el host no responde a ping
-sU --top-ports 20   UDP (SNMP, DNS...)
-oA base         guardar en los 3 formatos
```

---

## 3. Enumeración HTTP (web01:80)

```bash
whatweb http://10.10.20.10
curl -s -I http://10.10.20.10                # cabeceras: Server, X-Powered-By
curl -s http://10.10.20.10/ | sed 's/<[^>]*>//g' | sed '/^\s*$/d'
```
web01 es una app "Acme Cards" (Python). Fíjate en el formulario que genera una tarjeta con tu **nombre** → parámetro reflejado → candidato a **inyección de plantillas (SSTI)** (Guía 02).

### Fuzzing de directorios/archivos
```bash
feroxbuster -u http://10.10.20.10 -w /usr/share/wordlists/dirb/common.txt -x php,txt,html
# o
gobuster dir -u http://10.10.20.10 -w /usr/share/wordlists/dirb/common.txt
```
Rutas de interés: `/card` (el generador), `/health`.

### Probar el parámetro
```bash
curl -s -G http://10.10.20.10/card --data-urlencode 'name=TEST'          # refleja "TEST"
curl -s -G http://10.10.20.10/card --data-urlencode 'name={{7*7}}'       # ¿49? -> SSTI
```

---

## 4. Enumeración de servicios (referencia OSCP)

Los encontrarás en la red interna (dc01 = DC con SMB/LDAP/Kerberos/DNS; files01 = SMB/SSH). Ten esta chuleta lista para cuando pivotes.

### SMB (139/445)
```bash
nxc smb <IP>                                  # OS, dominio, signing, SMBv1
nxc smb <IP> -u '' -p ''                       # null session
nxc smb <IP> -u guest -p ''                    # guest
smbclient -L //<IP>/ -N                        # listar shares (null)
smbmap -H <IP> -u svc_web -p 'Webpass123!'     # permisos por share
enum4linux-ng -A <IP>
```

### LDAP (389/636) y dominio
```bash
nxc ldap <IP> -u <user> -p <pass> --users      # usuarios del dominio
nxc ldap <IP> -u <user> -p <pass> --groups
ldapsearch -x -H ldap://<IP> -b "DC=corp,DC=local" -D 'svc_web@corp.local' -w 'Webpass123!'
```

### Kerberos (88)
```bash
kerbrute userenum -d corp.local --dc <IP> users.txt   # validar usuarios sin auth
```

### SSH (22)
```bash
nmap -p22 -sV <IP>
hydra -l mrossi -P rockyou.txt ssh://<IP>       # fuerza bruta (si aplica)
```

---

## 5. Toma de notas (imprescindible)

Crea tu estructura de notas por máquina. Sugerencia:
```bash
mkdir -p ~/engagement/{web01,bof01,dc01,files01,loot}
```
Por cada host apunta: puertos, versiones, vulnerabilidades probadas (y su resultado), credenciales, y **próximos pasos**.

Ejemplo tras enumerar la DMZ:
```
# web01 10.10.20.10
  80/tcp http (Python/gunicorn) "Acme Cards"
  /card?name=  -> SSTI confirmada ({{7*7}}=49)   <- EXPLOTAR
# bof01 10.10.20.20
  9999/tcp  servicio "Acme License Server"       <- Buffer Overflow (Track B)
# Red interna sospechada: web01 quizá dual-homed -> revisar tras foothold
```

➡️ [Guía 02 · Ataques web (SSTI)](02-ataques-web.md)

# 🥷 Training OSCP — Laboratorio Avanzado

Laboratorio de práctica autocontenido para preparar la certificación **OSCP (Offensive Security Certified Professional)**.
Más completo y difícil que el de eJPT: incluye **Active Directory**, **buffer overflow**, **pivoting de doble salto** y escaladas de privilegios Linux/Windows.

> ⚠️ **Uso ético y legal.** Contiene sistemas *deliberadamente vulnerables*. Ejecútalo **solo de forma local y aislada**. Nunca lo expongas a Internet ni lo uses contra terceros.

---

## 🗺️ Topología

```
  ATACANTE (Kali)                 DMZ  (dmz_net 10.10.20.0/24)
  10.10.20.5  ───────────┬──────────────────────────────────────────┐
                         │                                           │
                    [web01]  10.10.20.10                        [bof01] 10.10.20.20
                    (web SSTI + privesc)                        (buffer overflow :9999)
                         │  172.16.50.100  (pata interna)
                         │
   ────────────────────  RED CORPORATIVA (corp_net 172.16.50.0/24)  ─────────────────
                         │   (solo accesible pivotando por web01)
              ┌──────────┴───────────┐
         [dc01] 172.16.50.10     [files01] 172.16.50.20
         Domain Controller       File server (Samba)
         CORP.LOCAL              + target Linux
```

**Dos "mundos" independientes que puedes atacar en cualquier orden:**
- **Track A — Máquinas + AD (la ruta principal):** comprometes `web01`, escalas a root, pivotas a la red corporativa y atacas el dominio **CORP.LOCAL** (`dc01`, `files01`) hasta hacerte **Domain Admin**.
- **Track B — Buffer Overflow:** `bof01` expone un servicio TCP vulnerable en el puerto 9999. Practicas la metodología completa de *stack buffer overflow* de 32 bits (fuzzing → offset → bad chars → EIP → shellcode).

---

## 🚀 Puesta en marcha

Requisitos: **Docker Desktop** en marcha (~6 GB libres; el primer build tarda).

### Windows (PowerShell)
```powershell
cd training_oscp
./start-lab.ps1
```
### Linux / macOS / Git Bash
```bash
cd training_oscp
docker compose up -d --build
```

Entra a tu Kali:
```bash
docker exec -it oscp-attacker bash
```
Apagar: `./stop-lab.ps1` (o `docker compose down -v`).

---

## 📚 Guías de estudio

En [`guides/`](guides/). Cubren el temario OSCP y se practican **contra este laboratorio**.

| # | Guía | Contenido |
|---|------|-----------|
| 00 | [Introducción y setup](guides/00-introduccion-y-setup.md) | Qué es la OSCP, montar el lab, mindset "Try Harder" |
| 01 | [Enumeración avanzada](guides/01-enumeracion-avanzada.md) | Metodología, nmap, fuzzing web, servicios |
| 02 | [Ataques web (SSTI y más)](guides/02-ataques-web.md) | SSTI→RCE, LFI, upload, foothold en web01 |
| 03 | [Privilege Escalation en Linux](guides/03-privesc-linux.md) | SUID, capabilities, cron, sudo, GTFOBins |
| 04 | [Pivoting y Tunneling](guides/04-pivoting-tunneling.md) | chisel, ligolo, proxychains, doble pivote |
| 05 | [Active Directory](guides/05-active-directory.md) | Enum SMB/LDAP, AS-REP roast, Kerberoast, spray, BloodHound |
| 06 | [Lateral Movement y DA](guides/06-lateral-movement-da.md) | Pass-the-Hash, reutilización, DCSync, Domain Admin |
| 07 | [**Buffer Overflow**](guides/07-buffer-overflow.md) | Metodología completa de stack BOF 32-bit |
| 08 | [Cheatsheet OSCP](guides/08-cheatsheet.md) | Todos los comandos en una hoja |

🏁 [**Walkthrough completo (SPOILERS)**](solutions/walkthrough.md) — solución paso a paso con todas las flags.

---

## 🎯 Flags / objetivos

| Flag | Reto |
|------|------|
| `FLAG-WEB01-USER`   | Foothold en web01 (SSTI → RCE) |
| `FLAG-WEB01-ROOT`   | PrivEsc a root en web01 |
| `FLAG-BOF01`        | Explotar el buffer overflow de bof01 |
| `FLAG-DC01-USER`    | Primer acceso al dominio (roasting/spray) |
| `FLAG-FILES01`      | Comprometer el file server interno |
| `FLAG-DC01-DA`      | Hacerte **Domain Admin** y volcar el dominio |

---

## 🧰 Estructura

```
training_oscp/
├── docker-compose.yml
├── start-lab.ps1 / stop-lab.ps1
├── machines/
│   ├── attacker/   ← Kali OSCP (impacket, netexec, evil-winrm, chisel, gdb, pwntools...)
│   ├── web01/      ← web SSTI + privesc + pivote
│   ├── bof01/      ← servicio TCP vulnerable (BOF 32-bit) + código fuente
│   ├── dc01/       ← Samba AD Domain Controller (CORP.LOCAL)
│   └── files01/    ← Samba file server + target Linux
├── guides/         ← 9 guías en español
└── solutions/      ← walkthrough con spoilers
```

---

## ❓ Notas

- **Ataca siempre desde `oscp-attacker`**, no desde Windows (para que la topología de red sea realista).
- La red `172.16.50.0/24` (AD) **no es accesible** hasta que pivotas por web01. Es intencional.
- **Metasploit** y algunas herramientas pesadas se instalan bajo demanda (ver Guía 00) para acelerar el primer build.
- `dc01` (Samba AD) tarda ~30-60s en provisionar el dominio tras arrancar. Dale un momento antes de atacarlo.

Empieza por la [Guía 00](guides/00-introduccion-y-setup.md). **Try Harder.** 🔥

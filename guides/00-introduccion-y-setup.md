# Guía 00 · Introducción y Setup (OSCP)

## ¿Qué es la OSCP?

La **OSCP (Offensive Security Certified Professional)** es la certificación de pentesting práctica más reconocida del sector. El examen dura **~24 horas** (+ 24h para el informe) y consiste en comprometer una red de máquinas:

- Un conjunto de **Active Directory** (normalmente 3 máquinas encadenadas, ~40 puntos).
- Varias **máquinas independientes** (standalone) Linux/Windows (~60 puntos).
- Necesitas **70/100** puntos para aprobar.

La OSCP evalúa que sepas hacer un pentest **de principio a fin, encadenando** enumeración → explotación → post-explotación → **pivoting** → escalada, y documentándolo todo.

### Diferencias clave con el eJPT
| | eJPT | **OSCP** |
|---|------|----------|
| Dificultad | Iniciación | Intermedia-alta |
| Active Directory | Básico | **Central (AD sets)** |
| Buffer Overflow | No | **Sí (metodología)** |
| Pivoting | Sencillo | **Doble pivote, túneles** |
| Escaladas | Guiadas | **Debes investigarlas** |
| Enfoque | Guiado | **Try Harder (autonomía)** |

> 🧠 **Mindset "Try Harder":** en la OSCP nadie te dice qué vulnerabilidad hay. Enumeras a fondo, formas hipótesis, pruebas, fallas, y vuelves a enumerar. La disciplina y las **notas** valen más que memorizar exploits.

---

## Este laboratorio

Reproduce los dos grandes bloques del examen:

- **Track A — Máquinas + Active Directory:** comprometes `web01` (web), escalas a root, **pivotas** a la red corporativa interna y atacas el dominio **CORP.LOCAL** (`dc01`, `files01`) hasta ser **Domain Admin**.
- **Track B — Buffer Overflow:** `bof01` expone un servicio TCP vulnerable; practicas la **metodología completa de stack BOF de 32 bits**.

### Topología
```
  Kali 10.10.20.5 ── DMZ 10.10.20.0/24 ──┬── web01 10.10.20.10 (+172.16.50.100) [pivote]
                                         └── bof01 10.10.20.20 (:9999 BOF)

  CORP 172.16.50.0/24 (solo por pivoting) ──┬── dc01   172.16.50.10 (AD DC, CORP.LOCAL)
                                            └── files01 172.16.50.20 (Samba + SSH)
```

---

## Montaje

Requisitos: **Docker Desktop** activo (~6 GB, primer build tarda por Kali + Samba AD).

```powershell
cd training_oscp
./start-lab.ps1            # o: docker compose up -d --build
```
```bash
docker exec -it oscp-attacker bash
```

> ⏳ **`dc01` tarda ~60-80s** en provisionar el dominio Samba tras arrancar. Si un ataque al DC falla al principio, espera un poco y reintenta.

Apagar: `./stop-lab.ps1` · Reset total: `./stop-lab.ps1 -Wipe` (o `docker compose down -v`).

---

## Tu arsenal (ya instalado en la Kali)

- **Enum/web:** nmap, gobuster, feroxbuster, whatweb, nikto, sqlmap
- **Active Directory:** `impacket-*` (GetNPUsers, GetUserSPNs, secretsdump, psexec, wmiexec…), **netexec** (`nxc`), **evil-winrm**, smbclient, smbmap, ldapsearch, kerbrute
- **Cracking:** john, hashcat, hydra + `rockyou.txt`
- **Pivoting:** **chisel**, **ligolo-ng** (`/opt/tools`), proxychains4
- **Exploit dev (BOF):** gdb+gef, pwntools, gcc-multilib

Extras pesados bajo demanda: `/opt/install-extras.sh` (Metasploit + bloodhound.py).

---

## Flujo recomendado

1. [01 · Enumeración avanzada](01-enumeracion-avanzada.md)
2. [02 · Ataques web (SSTI)](02-ataques-web.md) → foothold en web01
3. [03 · PrivEsc Linux](03-privesc-linux.md) → root en web01
4. [04 · Pivoting](04-pivoting-tunneling.md) → entrar a la red corp
5. [05 · Active Directory](05-active-directory.md) → enum, spray, roasting
6. [06 · Lateral movement y Domain Admin](06-lateral-movement-da.md)
7. [07 · Buffer Overflow](07-buffer-overflow.md) (Track B, independiente)
8. [08 · Cheatsheet](08-cheatsheet.md)

🏁 6 flags. Si te atascas: [walkthrough con spoilers](../solutions/walkthrough.md).

## Notas para el examen
- **Documenta cada comando y cada resultado.** Vas a necesitarlo para el informe y para no repetir trabajo.
- **Enumera antes de explotar.** El 80% del trabajo es enumeración.
- **Reutiliza credenciales** entre servicios y máquinas (password reuse).
- Cuando tengas shell: **¿otra red? ¿otras credenciales? ¿cómo escalo?**

➡️ [Guía 01 · Enumeración avanzada](01-enumeracion-avanzada.md)

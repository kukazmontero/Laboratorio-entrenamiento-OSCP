#!/usr/bin/env python3
"""
Acme Cards — generador de tarjetas de presentación corporativas.
VULNERABLE A PROPÓSITO: Server-Side Template Injection (SSTI) en Jinja2.
El parámetro 'name' se inserta en una plantilla renderizada dinámicamente.
"""
from flask import Flask, request, render_template_string

app = Flask(__name__)

PAGE = """
<!doctype html><html lang="es"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Acme Cards · Generador de tarjetas</title>
<style>
 body{font-family:system-ui,Segoe UI,sans-serif;background:#0e1116;color:#e7edf3;margin:0}
 header{background:#0d47a1;padding:16px 24px;font-weight:700;font-size:18px}
 main{max-width:720px;margin:0 auto;padding:32px 20px}
 .card{background:#161b22;border:1px solid #30363d;border-radius:12px;padding:28px;margin-top:20px}
 .card h2{margin:0 0 4px;color:#4aa3ff}
 form{display:flex;gap:10px;margin-top:16px}
 input{flex:1;padding:10px 12px;border-radius:8px;border:1px solid #30363d;background:#0d1117;color:#e7edf3}
 button{padding:10px 20px;border:0;border-radius:8px;background:#0d47a1;color:#fff;cursor:pointer}
 .muted{color:#8b949e;font-size:14px}
</style></head><body>
<header>🪪 Acme Cards — Generador de tarjetas corporativas</header>
<main>
  <p class="muted">Introduce tu nombre para generar tu tarjeta de presentación.</p>
  <form method="get" action="/card">
    <input name="name" placeholder="Tu nombre..." value="">
    <button type="submit">Generar</button>
  </form>
  %s
</main></body></html>
"""

CARD = """
  <div class="card">
    <h2>%s</h2>
    <p class="muted">Empleado de Acme Corp · Departamento de Innovación</p>
  </div>
"""

@app.route("/")
def index():
    return PAGE % ""

@app.route("/card")
def card():
    name = request.args.get("name", "")
    # VULNERABLE: el input del usuario se concatena y se renderiza como plantilla
    rendered_card = render_template_string(CARD % name)
    return PAGE % rendered_card

@app.route("/health")
def health():
    return "ok"

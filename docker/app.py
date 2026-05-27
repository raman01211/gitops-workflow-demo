import os
import socket
from flask import Flask, render_template_string

app = Flask(__name__)

INDEX_HTML = """<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>GitOps Demo - {{ environment }}</title>
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; display: flex; justify-content: center; align-items: center; min-height: 100vh; margin: 0; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; }
        .card { background: rgba(255,255,255,0.15); backdrop-filter: blur(10px); border-radius: 20px; padding: 3rem; text-align: center; box-shadow: 0 8px 32px rgba(0,0,0,0.1); }
        h1 { margin: 0 0 1rem; font-size: 2.5rem; }
        .badge { display: inline-block; background: rgba(255,255,255,0.25); padding: 0.25rem 1rem; border-radius: 20px; margin: 0.5rem; font-size: 0.9rem; }
        .info { margin-top: 2rem; font-size: 0.85rem; opacity: 0.8; }
    </style>
</head>
<body>
    <div class="card">
        <h1>GitOps Demo</h1>
        <div class="badge">Environment: {{ environment }}</div>
        <div class="badge">Version: {{ version }}</div>
        <div class="badge">Hostname: {{ hostname }}</div>
        <div class="info">Managed by ArgoCD | Deployed via Kustomize</div>
    </div>
</body>
</html>"""

ENVIRONMENT = os.getenv("ENVIRONMENT", "unknown")
VERSION = os.getenv("VERSION", "latest")
HOSTNAME = socket.gethostname()

@app.route("/")
def index():
    return render_template_string(INDEX_HTML, environment=ENVIRONMENT, version=VERSION, hostname=HOSTNAME)

@app.route("/health")
def health():
    return {"status": "healthy", "environment": ENVIRONMENT}, 200

@app.route("/ready")
def ready():
    return {"status": "ready", "environment": ENVIRONMENT}, 200

@app.route("/info")
def info():
    return {
        "environment": ENVIRONMENT,
        "version": VERSION,
        "hostname": HOSTNAME,
    }

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)

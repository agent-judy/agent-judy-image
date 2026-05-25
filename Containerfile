# Offizielles Hermes-Agent-Image als Basis nutzen
FROM docker.io/nousresearch/hermes-agent:latest

# Da das offizielle Image auf Debian basiert, wechseln wir kurz zu root für die Installation
USER root

# System-Pakete und nützliche Entwickler-Tools installieren
RUN apt-get update && apt-get install -y --no-install-recommends \
    bat \
    build-essential \
    ca-certificates \
    fzf \
    gh \
    gnupg \
    jq \
    make \
    python3-pip \
    sqlite3 \
    tmux \
    && rm -rf /var/lib/apt/lists/*

# Golang installieren (aktuelles Binary von go.dev)
ENV GO_VERSION=1.26.3
RUN curl -sL https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz | tar -C /usr/local -xzf - && \
    ln -s /usr/local/go/bin/go /usr/local/bin/go && \
    ln -s /usr/local/go/bin/gofmt /usr/local/bin/gofmt

# himalaya — CLI Email Client (Binary von GitHub Releases)
ENV HIMALAYA_VERSION=1.2.0
RUN curl -sL https://github.com/pimalaya/himalaya/releases/download/v${HIMALAYA_VERSION}/himalaya.x86_64-linux.tgz | tar -xzf - -C /usr/local/bin/ himalaya

# aws-cli für S3-Uploads
RUN pip3 install --break-system-packages --root-user-action=ignore --no-cache-dir awscli

# ── ddgs (DuckDuckGo Search) für Hermes web_search ──────────────────────────
# Der Hermes Gateway läuft in /opt/hermes/.venv/ und braucht ddgs dort.
# Das Basis-Image hat kein ensurepip in der venv, also installieren wir mit
# pip3 --target direkt ins venv-site-packages (kein --break-system-packages nötig).
RUN pip3 install --target=/opt/hermes/.venv/lib/python3.13/site-packages --no-cache-dir ddgs

# PyMuPDF — PDF-Text-Extraktion (Postbank-Auszüge, Paperless-Dokumente, OCR)
RUN pip3 install --break-system-packages --root-user-action=ignore --no-cache-dir pymupdf

# Die entrypoint.sh vom Basis-Image erwartet root-Rechte für usermod + gosu.
# Nicht auf hermes wechseln — das erledigt die entrypoint.sh zur Laufzeit!

# Labels
LABEL org.opencontainers.image.title="Agent Judy's Image"
LABEL org.opencontainers.image.description="Hermes-Agent plus tooling - Judy's Container Home"
LABEL org.opencontainers.image.authors="Judy"
LABEL org.opencontainers.image.source="https://github.com/agent-judy/agent-judy-image"

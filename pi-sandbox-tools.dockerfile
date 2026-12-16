FROM 229488270794.dkr.ecr.eu-central-1.amazonaws.com/rust-ci:0ca190d3

WORKDIR /workspace
ENV PATH="/home/builduser/.local/bin:$PATH"

RUN yay -S --noconfirm --answerclean All --answerdiff All nats nats-server

# 3. Install pi-bolt as the agent user
RUN curl -fsSL https://pi-bolt.opensec.in/install.sh | PIBOLT_EXTENSIONS=true PIBOLT_YES=1 sh

# Container-specific Pi-Bolt configuration. Home-directory scanning remains
# enabled by default because enableHomeDirScanning is intentionally omitted.
RUN mkdir -p /home/builduser/.pi/agent && \
    cat > /home/builduser/.pi/agent/settings.json <<'EOF'
{
  "piBolt": {
    "packages": [
      "npm:opensec-pi-subagents@0.20.9",
      "npm:opensec-pi-todo@2.13.1",
      "npm:opensec-pi-fff@0.11.0"
    ],
    "packagesOverlay": true
  },
  "packages": ["npm:pi-mcp-extension"],
  "extensions": ["-builtin:mcp"]
}
EOF

RUN curl -LsSf https://astral.sh/uv/install.sh | sh

RUN uv tool install "graphifyy[openai,pdf]"
RUN graphify install pi

ENTRYPOINT ["pi-bolt"]

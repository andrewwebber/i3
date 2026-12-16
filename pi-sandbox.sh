#!/usr/bin/bash

OPENAI_API_KEY=`pass platform.openai.com/andrew`

# Allocate a terminal only for an interactive caller. Benchmark runners capture JSON
# output through pipes, so `-t` would make Docker reject the invocation.
docker_args=(run --rm --net=host)
if [[ -t 0 && -t 1 ]]; then
  docker_args+=(-it)
fi

docker "${docker_args[@]}" \
  -v "$(pwd):/workspace" \
  -v "$HOME/.agents:/home/agent/.agents" \
  -v "$HOME/.agents:/home/builduser/.agents" \
  -v "$HOME/.pi/mcp.json:/home/builduser/.pi/agent/mcp.json" \
  --cap-drop=ALL --security-opt=no-new-privileges --pids-limit=512 \
  -e OPENAI_API_KEY="$OPENAI_API_KEY" \
  -e CARGO_TERM_QUIET=true \
  pi-sandbox:latest "$@"

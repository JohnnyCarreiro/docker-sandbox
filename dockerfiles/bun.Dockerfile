FROM oven/bun:1.3.6
RUN apt-get update && apt-get install -y zsh && rm -rf /var/lib/apt/lists/*

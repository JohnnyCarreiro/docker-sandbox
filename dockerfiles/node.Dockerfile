FROM node:24.10.0
RUN apt-get update && apt-get install -y zsh && rm -rf /var/lib/apt/lists/*

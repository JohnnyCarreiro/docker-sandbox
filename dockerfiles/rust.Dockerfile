FROM rust:1.93.1
RUN apt-get update && apt-get install -y zsh && rm -rf /var/lib/apt/lists/*

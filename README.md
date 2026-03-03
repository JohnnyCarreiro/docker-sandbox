# docker-sandbox

Isolated development environments in Docker containers for **Node.js**, **Bun**, and **Rust** projects.

The script automatically detects the project language and opens an interactive shell inside a container with the corresponding runtime, mounting the project directory at `/app`.

## Requirements

- [Docker](https://docs.docker.com/get-docker/) (with Docker Compose v2)
- [Zsh](https://www.zsh.org/)

## Installation

Clone the repository and make the script executable:

```sh
git clone <repository-url> docker-sandbox
chmod +x docker-sandbox/sandbox.sh
```

Optionally, create an alias or symlink to use the command from anywhere:

```sh
# alias in ~/.zshrc
alias sandbox="$HOME/Dev/docker-sandbox/sandbox.sh"
```

## Usage

```
sandbox [language] <path> [--shell]
```

| Argument   | Description                                        |
|------------|----------------------------------------------------|
| `language` | Optional. Force a language: `node`, `bun`, `rust`  |
| `path`     | Required. Project path (e.g. `.`, `~/proj`)        |
| `--shell`  | Optional. Use `zsh` instead of the default `bash`  |

### Examples

```sh
# Auto-detect language and open bash
sandbox .

# Auto-detect language and open zsh
sandbox . --shell

# Force Node.js
sandbox node .

# Force Rust in another directory
sandbox rust ~/my-project
```

## Automatic language detection

When no language is specified, the script detects it based on the directory contents:

| File found                  | Detected language |
|-----------------------------|-------------------|
| `Cargo.toml`               | Rust              |
| `bun.lockb` / `bunfig.toml`| Bun               |
| `package.json`             | Node.js           |

If no known file is found, the script displays an error and suggests specifying the language manually.

## Docker images

Each language uses a base image with `zsh` installed:

| Language | Base image          |
|----------|---------------------|
| Node.js  | `node:24.10.0`      |
| Bun      | `oven/bun:1.3.6`    |
| Rust     | `rust:1.93.1`       |

## Project structure

```
docker-sandbox/
├── sandbox.sh              # Main script
├── compose/
│   ├── node.yaml           # Compose for Node.js
│   ├── bun.yaml            # Compose for Bun
│   └── rust.yaml           # Compose for Rust
└── dockerfiles/
    ├── node.Dockerfile      # Node.js + zsh image
    ├── bun.Dockerfile       # Bun + zsh image
    └── rust.Dockerfile      # Rust + zsh image
```

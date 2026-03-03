#!/bin/zsh

SCRIPT_DIR="${0:a:h}"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

show_usage() {
    echo "${YELLOW}Usage:${NC}"
    echo "  sandbox [language] <path> [--shell]"
    echo ""
    echo "${YELLOW}Languages:${NC} node, bun, rust"
    echo "${YELLOW}Options:${NC}"
    echo "  --shell    Open zsh instead of bash"
    echo ""
    echo "${YELLOW}Examples:${NC}"
    echo "  sandbox .                    Auto-detect language, open bash"
    echo "  sandbox . --shell            Auto-detect language, open zsh"
    echo "  sandbox node .               Force node, open bash"
    echo "  sandbox rust ~/project       Force rust, open bash"
}

# Parse args
use_shell=false
positional=()

for arg in "$@"; do
    if [[ "$arg" == "--shell" ]]; then
        use_shell=true
    else
        positional+=("$arg")
    fi
done

if [[ ${#positional[@]} -eq 0 ]]; then
    show_usage
    exit 1
fi

# Determine language and path
lang=""
project_path=""
known_langs=(node bun rust)

if (( ${known_langs[(Ie)${positional[1]}]} )); then
    lang="${positional[1]}"
    project_path="${positional[2]}"
else
    project_path="${positional[1]}"
fi

if [[ -z "$project_path" ]]; then
    echo "${RED}Error: No path specified${NC}"
    show_usage
    exit 1
fi

# Resolve to absolute path
project_path="${project_path:a}"

# Validate path exists
if [[ ! -d "$project_path" ]]; then
    echo "${RED}Error: Directory '$project_path' does not exist${NC}"
    exit 1
fi

# Check Docker is running
if ! docker info &>/dev/null; then
    echo "${RED}Error: Docker is not running${NC}"
    exit 1
fi

# Auto-detect language if not specified
if [[ -z "$lang" ]]; then
    if [[ -f "$project_path/Cargo.toml" ]]; then
        lang="rust"
    elif [[ -f "$project_path/bun.lockb" || -f "$project_path/bunfig.toml" ]]; then
        lang="bun"
    elif [[ -f "$project_path/package.json" ]]; then
        lang="node"
    else
        echo "${RED}Error: Could not detect language in '$project_path'${NC}"
        echo "${YELLOW}Hint: Specify the language explicitly (node, bun, rust)${NC}"
        exit 1
    fi
fi

# Set shell command
shell_cmd="/bin/bash"
if [[ "$use_shell" == true ]]; then
    shell_cmd="/bin/zsh"
fi

echo "${GREEN}Starting sandbox...${NC}"
echo "  Language: $lang"
echo "  Path:     $project_path"
echo "  Shell:    $shell_cmd"

# Execute
PROJECT_PATH="$project_path" docker compose -f "$SCRIPT_DIR/compose/${lang}.yaml" run --rm sandbox "$shell_cmd"

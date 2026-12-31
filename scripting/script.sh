#!/usr/bin/env bash
set -euo pipefail

# Default values for optional parameters
NAME="World"
COUNT=1
VERBOSE=false
OUTPUT=""
POSITIONAL_ARGS=()

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS] [--] [ARGS...]

Example bash script demonstrating optional parameters.

Options:
  -n, --name NAME      Name to greet (default: "World")
  -c, --count NUM      Number of times to print (default: 1)
  -o, --output FILE    Write output to FILE instead of stdout
  -v, --verbose        Enable verbose output
  -h, --help           Show this help message and exit

Examples:
  $(basename "$0")
  $(basename "$0") -n Alice -c 3 -v
  $(basename "$0") --name="Bob" --count=2 extra1 extra2
EOF
}

require_value() {
    local opt="$1"
    local val="${2-}"
    if [[ -z "$val" ]]; then
        echo "Error: Option '$opt' requires a value." >&2
        exit 1
    fi
}

# Parse optional flags and positional arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        -n|--name)
            require_value "$1" "${2-}"
            NAME="$2"
            shift 2
            ;;
        --name=*)
            NAME="${1#*=}"
            require_value "--name" "$NAME"
            shift
            ;;
        -c|--count)
            require_value "$1" "${2-}"
            COUNT="$2"
            shift 2
            ;;
        --count=*)
            COUNT="${1#*=}"
            require_value "--count" "$COUNT"
            shift
            ;;
        -o|--output)
            require_value "$1" "${2-}"
            OUTPUT="$2"
            shift 2
            ;;
        --output=*)
            OUTPUT="${1#*=}"
            require_value "--output" "$OUTPUT"
            shift
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            POSITIONAL_ARGS+=("$@")
            break
            ;;
        -*)
            echo "Error: Unknown option '$1'." >&2
            usage >&2
            exit 1
            ;;
        *)
            POSITIONAL_ARGS+=("$1")
            shift
            ;;
    esac
done

# Validate parameters
if ! [[ "$COUNT" =~ ^[1-9][0-9]*$ ]]; then
    echo "Error: --count must be a positive integer (got '$COUNT')." >&2
    exit 1
fi

if [[ "$VERBOSE" == true ]]; then
    echo "[verbose] name=$NAME count=$COUNT output=${OUTPUT:-<stdout>} positional=(${POSITIONAL_ARGS[*]-})" >&2
fi

run() {
    for ((i = 1; i <= COUNT; i++)); do
        echo "Hello, $NAME!"
    done

    if [[ ${#POSITIONAL_ARGS[@]} -gt 0 ]]; then
        echo "Extra arguments: ${POSITIONAL_ARGS[*]}"
    fi
}

if [[ -n "$OUTPUT" ]]; then
    run > "$OUTPUT"
else
    run
fi

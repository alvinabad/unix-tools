#!/bin/bash
#
# Template for a script that accepts optional parameters.
# Every option may be omitted; defaults are used instead.

set -euo pipefail

PROG=$(basename "$0")

# Defaults
NAME="World"
COUNT=1
OUTPUT=""
VERBOSE=false

usage() {
    cat <<USAGE
Usage: $PROG [options] [--] [args...]

Options:
  -n, --name NAME     Name to greet (default: $NAME)
  -c, --count N       Number of times to greet (default: $COUNT)
  -o, --output FILE   Write to FILE (default: stdout)
  -v, --verbose       Print the settings in use to stderr
  -h, --help          Show this help

Options with values accept both "--name NAME" and "--name=NAME".
USAGE
    exit 1
}

die() {
    echo "$PROG: $*" >&2
    echo "Try '$PROG --help' for more information." >&2
    exit 2
}

# Usage: need_value OPTION REMAINING_ARG_COUNT
need_value() {
    [ "$2" -ge 2 ] || die "option '$1' requires a value"
}

[ $# -ne 0 ] || usage

ARGS=()
while [ $# -gt 0 ]; do
    case "$1" in
        # Split --option=value into two arguments
        --?*=*)       opt=$1; shift; set -- "${opt%%=*}" "${opt#*=}" "$@"; continue ;;
        -n|--name)    need_value "$1" $#; NAME=$2; shift 2 ;;
        -c|--count)   need_value "$1" $#; COUNT=$2; shift 2 ;;
        -o|--output)  need_value "$1" $#; OUTPUT=$2; shift 2 ;;
        -v|--verbose) VERBOSE=true; shift ;;
        -h|--help)    usage; exit 0 ;;
        --)           shift; ARGS+=("$@"); break ;;
        -?*)          die "unknown option '$1'" ;;
        *)            ARGS+=("$1"); shift ;;
    esac
done

[[ $COUNT =~ ^[1-9][0-9]*$ ]] || die "count must be a positive integer: '$COUNT'"

if $VERBOSE; then
    {
        echo "name:   $NAME"
        echo "count:  $COUNT"
        echo "output: ${OUTPUT:-stdout}"
        echo "args:   ${ARGS[*]:-(none)}"
    } >&2
fi

if [ -n "$OUTPUT" ]; then
    exec > "$OUTPUT"
fi

# Replace the code below with your own
for ((i = 0; i < COUNT; i++)); do
    echo "Hello, $NAME!"
done

for arg in ${ARGS[@]+"${ARGS[@]}"}; do
    echo "Argument: $arg"
done

if [[ ! -v ARGS[3] ]]; then
    echo "ARGS[3] does not exist"
fi

echo "ALL: ${ARGS[@]}"
echo "arg0: ${ARGS[0]}"
echo "arg1: ${ARGS[1]}"
[[ ! -v ARGS[3] ]] || echo "arg2: ${ARGS[2]}"
echo "Num args: ${#ARGS[@]}"

echo "ALL DONE."

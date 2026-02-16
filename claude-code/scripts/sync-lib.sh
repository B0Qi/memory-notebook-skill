#!/bin/bash
# sync-lib.sh - Shared sync helpers for memory-notebook scripts

set -e

mn_log() {
    echo "[Memory Notebook] $*"
}

mn_warn() {
    echo "[Memory Notebook] WARNING: $*"
}

mn_find_config() {
    if [[ -f "$HOME/.claude/skills/memory-notebook/config.json" ]]; then
        CONFIG_FILE="$HOME/.claude/skills/memory-notebook/config.json"
        return 0
    fi
    if [[ -f "$HOME/.config/memory-notebook/config.json" ]]; then
        CONFIG_FILE="$HOME/.config/memory-notebook/config.json"
        return 0
    fi
    return 1
}

mn_bool_true() {
    case "${1:-}" in
        true|TRUE|True|1|yes|YES|Yes|y|Y|on|ON|On)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

mn_load_config() {
    if ! mn_find_config; then
        return 1
    fi

    if ! command -v jq >/dev/null 2>&1; then
        mn_warn "jq not found; cannot read config"
        return 1
    fi

    MEMORY_REPO=$(jq -r '.memory_repo // ""' "$CONFIG_FILE" 2>/dev/null || echo "")
    AUTO_SYNC=$(jq -r '.auto_sync // true' "$CONFIG_FILE" 2>/dev/null || echo "true")
    DEFAULT_BRANCH=$(jq -r '.default_branch // "main"' "$CONFIG_FILE" 2>/dev/null || echo "main")
    SYNC_MAX_RETRIES=$(jq -r '.sync_max_retries // 3' "$CONFIG_FILE" 2>/dev/null || echo "3")
    SYNC_LOCK_TIMEOUT_SEC=$(jq -r '.sync_lock_timeout_sec // 15' "$CONFIG_FILE" 2>/dev/null || echo "15")
    SYNC_CONFLICT_MODE=$(jq -r '.sync_conflict_mode // "branch-marker"' "$CONFIG_FILE" 2>/dev/null || echo "branch-marker")
    SYNC_ON_START=$(jq -r '.sync_on_start // true' "$CONFIG_FILE" 2>/dev/null || echo "true")
    QMD_UPDATE_ON_START=$(jq -r '.qmd_update_on_start // true' "$CONFIG_FILE" 2>/dev/null || echo "true")
    QMD_EMBED_ON_STOP=$(jq -r '.qmd_embed_on_stop // true' "$CONFIG_FILE" 2>/dev/null || echo "true")

    return 0
}

mn_validate_memory_repo() {
    if [[ -z "$MEMORY_REPO" || "$MEMORY_REPO" == "null" || "$MEMORY_REPO" == "/path/to/your/memory-notebook-repo" ]]; then
        return 1
    fi
    if [[ ! -d "$MEMORY_REPO/.git" ]]; then
        return 1
    fi
    return 0
}

mn_repo_has_changes() {
    if git -C "$MEMORY_REPO" diff --quiet \
        && git -C "$MEMORY_REPO" diff --cached --quiet \
        && [[ -z "$(git -C "$MEMORY_REPO" ls-files --others --exclude-standard)" ]]; then
        return 1
    fi
    return 0
}

mn_repo_is_dirty() {
    if ! git -C "$MEMORY_REPO" diff --quiet \
        || ! git -C "$MEMORY_REPO" diff --cached --quiet \
        || [[ -n "$(git -C "$MEMORY_REPO" ls-files --others --exclude-standard)" ]]; then
        return 0
    fi
    return 1
}

mn_has_origin() {
    git -C "$MEMORY_REPO" remote | grep -qx "origin"
}

mn_acquire_lock() {
    local timeout="${SYNC_LOCK_TIMEOUT_SEC:-15}"
    local waited=0

    MN_LOCK_DIR="$MEMORY_REPO/.sync.lock"

    while ! mkdir "$MN_LOCK_DIR" 2>/dev/null; do
        if [[ -f "$MN_LOCK_DIR/pid" ]]; then
            local lock_pid
            lock_pid="$(cat "$MN_LOCK_DIR/pid" 2>/dev/null || true)"
            if [[ -n "$lock_pid" ]] && ! kill -0 "$lock_pid" 2>/dev/null; then
                rm -rf "$MN_LOCK_DIR" 2>/dev/null || true
                continue
            fi
        fi

        if (( waited >= timeout )); then
            return 1
        fi

        sleep 1
        waited=$((waited + 1))
    done

    echo "$$" > "$MN_LOCK_DIR/pid"
    return 0
}

mn_release_lock() {
    if [[ -z "${MN_LOCK_DIR:-}" ]]; then
        return 0
    fi

    if [[ -f "$MN_LOCK_DIR/pid" ]]; then
        local lock_pid
        lock_pid="$(cat "$MN_LOCK_DIR/pid" 2>/dev/null || true)"
        if [[ "$lock_pid" != "$$" ]]; then
            return 0
        fi
    fi

    rm -rf "$MN_LOCK_DIR" 2>/dev/null || true
}

mn_run_with_timeout() {
    local timeout_sec="$1"
    shift

    "$@" &
    local cmd_pid=$!
    local start_ts
    start_ts="$(date +%s)"

    while kill -0 "$cmd_pid" 2>/dev/null; do
        local now_ts
        now_ts="$(date +%s)"
        if (( now_ts - start_ts >= timeout_sec )); then
            kill -TERM "$cmd_pid" 2>/dev/null || true
            sleep 1
            kill -KILL "$cmd_pid" 2>/dev/null || true
            wait "$cmd_pid" 2>/dev/null || true
            return 124
        fi
        sleep 1
    done

    if wait "$cmd_pid"; then
        return 0
    fi
    return $?
}

mn_retry() {
    local max_retries="$1"
    shift

    local attempt=1
    while (( attempt <= max_retries )); do
        if "$@"; then
            return 0
        fi

        if (( attempt == max_retries )); then
            return 1
        fi

        attempt=$((attempt + 1))
        sleep 1
    done
}

mn_is_rebase_conflict() {
    if [[ -d "$MEMORY_REPO/.git/rebase-merge" || -d "$MEMORY_REPO/.git/rebase-apply" ]]; then
        return 0
    fi
    if [[ -n "$(git -C "$MEMORY_REPO" ls-files -u 2>/dev/null)" ]]; then
        return 0
    fi
    return 1
}

mn_abort_rebase() {
    git -C "$MEMORY_REPO" rebase --abort >/dev/null 2>&1 || true
}

mn_create_conflict_branch() {
    local ts host branch
    ts="$(date +%Y%m%d-%H%M%S)"
    host="$(hostname 2>/dev/null || echo "host")"
    host="${host//[^a-zA-Z0-9._-]/-}"
    branch="sync-conflict/${host}-${ts}"
    git -C "$MEMORY_REPO" branch "$branch" HEAD >/dev/null 2>&1 || true
    echo "$branch"
}

mn_write_conflict_marker() {
    local branch="$1"
    local reason="$2"
    local ts marker

    ts="$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$MEMORY_REPO/.sync-state"
    marker="$MEMORY_REPO/.sync-state/conflict-${ts}.md"

    {
        echo "# Memory Notebook Sync Conflict"
        echo
        echo "- Time: $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
        echo "- Reason: $reason"
        echo "- Branch: $branch"
        echo
        echo "## Git Status"
        echo '```'
        git -C "$MEMORY_REPO" status --short || true
        echo '```'
        echo
        echo "## Recovery"
        echo '```bash'
        echo "cd \"$MEMORY_REPO\""
        echo "git checkout \"$branch\""
        echo "git status"
        echo "# resolve conflicts manually, then:"
        echo "git add -A"
        echo "git rebase --continue || true"
        echo "git push origin HEAD"
        echo '```'
    } > "$marker"

    echo "$marker"
}

mn_count_open_handoffs() {
    local handoff_dir="$1"
    local count=0
    local file status

    if [[ ! -d "$handoff_dir" ]]; then
        echo "0"
        return 0
    fi

    shopt -s nullglob
    for file in "$handoff_dir"/*.md; do
        status="$(sed -n '1,40p' "$file" | awk -F': *' '/^status:/ {print tolower($2); exit}' | tr -d '"' | tr -d "'")"
        if [[ "$status" == "open" ]]; then
            count=$((count + 1))
        fi
    done
    shopt -u nullglob

    echo "$count"
}

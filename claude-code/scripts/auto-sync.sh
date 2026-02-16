#!/bin/bash
# auto-sync.sh - Auto-sync memory repo on session end
# Called by Stop hook

set -e

# Ensure bun-installed tools (qmd) are in PATH
[[ -d "$HOME/.bun/bin" ]] && export PATH="$HOME/.bun/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=sync-lib.sh
source "$SCRIPT_DIR/sync-lib.sh"

if ! mn_load_config; then
    mn_log "Config not found, skipping sync"
    exit 0
fi

if ! mn_validate_memory_repo; then
    mn_log "Memory repo not configured or missing"
    exit 0
fi

if ! mn_bool_true "$AUTO_SYNC"; then
    exit 0
fi

if ! mn_repo_has_changes; then
    exit 0
fi

if ! mn_acquire_lock; then
    mn_warn "Could not acquire sync lock within ${SYNC_LOCK_TIMEOUT_SEC}s; skipping auto-sync"
    exit 0
fi
trap 'mn_release_lock' EXIT

PROJECT_NAME=$("$SCRIPT_DIR/detect-project.sh" 2>/dev/null || echo "unknown")
DATE="$(date +%Y-%m-%d)"
TIME="$(date +%H:%M)"

git -C "$MEMORY_REPO" add -A
if ! git -C "$MEMORY_REPO" commit -m "Auto-sync: $PROJECT_NAME - $DATE $TIME" >/dev/null 2>&1; then
    mn_log "Nothing to commit"
    exit 0
fi

if mn_has_origin; then
    max_retries="${SYNC_MAX_RETRIES:-3}"
    attempt=1
    sync_ok=0

    while (( attempt <= max_retries )); do
        if ! git -C "$MEMORY_REPO" pull --rebase --autostash origin "$DEFAULT_BRANCH" >/dev/null 2>&1; then
            if mn_is_rebase_conflict; then
                mn_abort_rebase
                if [[ "$SYNC_CONFLICT_MODE" == "branch-marker" ]]; then
                    conflict_branch="$(mn_create_conflict_branch)"
                    marker_file="$(mn_write_conflict_marker "$conflict_branch" "rebase-conflict")"
                    mn_warn "Rebase conflict detected. Saved work to branch '$conflict_branch'."
                    mn_warn "Recovery marker created: $marker_file"
                else
                    mn_warn "Rebase conflict detected; rebase aborted"
                fi
                exit 0
            fi

            mn_warn "Pull failed on attempt ${attempt}/${max_retries}"
            attempt=$((attempt + 1))
            sleep 1
            continue
        fi

        if git -C "$MEMORY_REPO" push origin HEAD >/dev/null 2>&1; then
            sync_ok=1
            break
        fi

        mn_warn "Push failed on attempt ${attempt}/${max_retries}"
        attempt=$((attempt + 1))
        sleep 1
    done

    if (( sync_ok == 0 )); then
        mn_warn "Sync did not complete after ${max_retries} attempts; will retry next session"
    fi
fi

if command -v qmd >/dev/null 2>&1; then
    qmd update >/dev/null 2>&1 || true
    if mn_bool_true "$QMD_EMBED_ON_STOP"; then
        qmd embed >/dev/null 2>&1 || true
    fi
fi

mn_log "Synced successfully"

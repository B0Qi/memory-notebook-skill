#!/bin/bash
# session-start.sh - Sync memory notebook and display status on session start

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=sync-lib.sh
source "$SCRIPT_DIR/sync-lib.sh"

if ! mn_load_config; then
    exit 0
fi

if ! mn_validate_memory_repo; then
    mn_log "Memory repo not configured - run 'memory-notebook config' to set up"
    exit 0
fi

PROJECT_NAME=$("$SCRIPT_DIR/detect-project.sh" 2>/dev/null || echo "unknown")
DATE="$(date +%Y-%m-%d)"
PROJECT_DIR="$MEMORY_REPO/projects/$PROJECT_NAME"

if mn_bool_true "$SYNC_ON_START"; then
    if mn_acquire_lock; then
        trap 'mn_release_lock' EXIT

        if mn_repo_is_dirty; then
            mn_warn "Local memory repo has uncommitted changes; skipping startup pull"
        elif mn_has_origin; then
            if ! mn_run_with_timeout 15 env MEMORY_REPO="$MEMORY_REPO" DEFAULT_BRANCH="$DEFAULT_BRANCH" bash -c '
                git -C "$MEMORY_REPO" fetch origin "$DEFAULT_BRANCH" >/dev/null 2>&1 &&
                git -C "$MEMORY_REPO" pull --rebase --autostash origin "$DEFAULT_BRANCH" >/dev/null 2>&1
            '; then
                if mn_is_rebase_conflict; then
                    mn_abort_rebase
                    if [[ "$SYNC_CONFLICT_MODE" == "branch-marker" ]]; then
                        conflict_branch="$(mn_create_conflict_branch)"
                        marker_file="$(mn_write_conflict_marker "$conflict_branch" "startup-pull-conflict")"
                        mn_warn "Startup pull conflict detected. Saved work to branch '$conflict_branch'."
                        mn_warn "Recovery marker created: $marker_file"
                    fi
                fi
                mn_warn "Startup sync failed or timed out (15s); continuing without blocking"
                mn_warn "Run /memo sync to retry manually"
            fi
        fi

        if mn_bool_true "$QMD_UPDATE_ON_START" && command -v qmd >/dev/null 2>&1; then
            qmd update >/dev/null 2>&1 || true
        fi
    else
        mn_warn "Could not acquire sync lock within ${SYNC_LOCK_TIMEOUT_SEC}s; continuing"
    fi
fi

if [[ ! -d "$PROJECT_DIR" ]]; then
    mn_log "Project '$PROJECT_NAME' not initialized. Use /memo init"
    exit 0
fi

DAILY_LOG="$PROJECT_DIR/daily/$DATE.md"
if [[ -f "$DAILY_LOG" ]]; then
    mn_log "Today's log exists for $PROJECT_NAME"
else
    mn_log "No daily log yet - use /memo today"
fi

OPEN_HANDOFFS="$(mn_count_open_handoffs "$PROJECT_DIR/handoffs")"
if [[ "$OPEN_HANDOFFS" -gt 0 ]]; then
    mn_log "Open handoffs for $PROJECT_NAME: $OPEN_HANDOFFS"
fi

if mn_repo_is_dirty; then
    mn_log "Uncommitted changes pending"
fi

#!/bin/bash
#
# Merge-based rebase: bring a branch up to date with origin/<target> by merging
# it onto a staging branch cut from the target, keeping a backup branch for undo.
#
# Safe to run without a terminal: it never opens an editor or waits for input.
#
# Exit codes:
#   0  success
#   1  failure; see the ERROR message
#   2  usage error
#   3  paused on merge conflicts; resolve, then --continue or --abort

# import formatting
. "$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )/lib/all.sh"

EXIT_FAIL=1
EXIT_USAGE=2
EXIT_CONFLICT=3

# How to invoke this script, for the commands it prints. The install.sh
# wrapper sets GIT_SKILLS_CMD so installed copies print the short name.
if [ -n "${GIT_SKILLS_CMD:-}" ]; then
    SELF=$GIT_SKILLS_CMD
    NAME=$GIT_SKILLS_CMD
else
    SELF=$(printf '%q' "$0")
    NAME=$(basename "$0")
fi

usage() {
    cat <<EOF
$NAME brings a branch up to date with a target branch from origin by merging,
and keeps a backup branch for undo.

${USAGE} $NAME [-b branch] [-p prefix] <target_branch>
       $NAME [-p prefix] --continue | --abort
       $NAME [-p prefix] [-y] -D <pattern>

${BOLD}Flags:${NORM}
  -b <branch>   Branch to rebase; default is the current branch
  -p <prefix>   Prefix for generated branches; default is _
  --continue    Finish a rebase paused on merge conflicts, once they are
                resolved and staged
  --abort       Cancel a paused rebase and leave the branch unchanged
  -D <pattern>  Delete backup branches matching <prefix>backup/<pattern>
                (extended regex; use . for all)
  -y            With -D, delete without asking; required without a terminal
  -h            Display this help message

${BOLD}Exit codes:${NORM}
  0  success
  1  failure; see the ERROR message
  2  usage error
  3  paused on merge conflicts; resolve, then --continue or --abort
EOF
}

die() {
    printf '%s %s\n' "$ERROR" "$1" >&2
    exit "${2:-$EXIT_FAIL}"
}

usage_error() {
    printf '%s %s\n\n' "$ERROR" "$1" >&2
    usage >&2
    exit $EXIT_USAGE
}

branch_exists() {
    git show-ref --verify --quiet "refs/heads/$1"
}

current_branch() {
    git symbolic-ref --short -q HEAD
}

merge_in_progress() {
    git rev-parse -q --verify MERGE_HEAD > /dev/null 2>&1
}

# true if tracked files have staged or unstaged changes
tree_dirty() {
    [ -n "$(git status --porcelain --untracked-files=no)" ]
}

set_branch_names() {
    STAGING_BRANCH="${BRANCH_PREFIX}staging/${FEATURE_BRANCH}"
    BACKUP_BRANCH="${BRANCH_PREFIX}backup/${FEATURE_BRANCH}"
}

# Return to the feature branch and remove the generated branches
cleanup_branches() {
    if [ "$(current_branch)" != "$FEATURE_BRANCH" ]; then
        git checkout -q "$FEATURE_BRANCH" || {
            printf '%s %s\n' "$ERROR" "failed to return to $FEATURE_BRANCH; currently on $(current_branch)" >&2
            return 1
        }
    fi
    branch_exists "$STAGING_BRANCH" && git branch -q -D "$STAGING_BRANCH"
    branch_exists "$BACKUP_BRANCH" && git branch -q -D "$BACKUP_BRANCH"
    return 0
}

# Require a paused rebase: HEAD on <prefix>staging/<feature>
require_paused() {
    local current
    current=$(current_branch)
    case "$current" in
        "${BRANCH_PREFIX}staging/"?*)
            FEATURE_BRANCH=${current#"${BRANCH_PREFIX}staging/"}
            ;;
        *)
            die "no rebase in progress: expected to be on a ${BRANCH_PREFIX}staging/<branch> branch, but on ${current:-a detached HEAD}"
            ;;
    esac
    set_branch_names
    branch_exists "$FEATURE_BRANCH" || die "branch $FEATURE_BRANCH no longer exists; cannot finish the rebase paused on $STAGING_BRANCH"
}

report_paused() {
    local unmerged
    unmerged=$(git diff --name-only --diff-filter=U)
    echo
    echo "Rebase paused on $STAGING_BRANCH: the merge needs resolving."
    if [ -n "$unmerged" ]; then
        echo
        echo "Conflicted files:"
        printf '%s\n' "$unmerged" | sed 's/^/  /'
    fi
    echo
    echo "Resolve them, stage each file with 'git add <file>', then run:"
    echo "  ${SELF}${PREFIX_ARG} --continue"
    echo "To cancel and leave $FEATURE_BRANCH unchanged:"
    echo "  ${SELF}${PREFIX_ARG} --abort"
}

# Point the feature branch at the merged staging branch
# Args: $1 = success message
finish() {
    git checkout -q "$FEATURE_BRANCH" && git reset -q --hard "$STAGING_BRANCH" || \
        die "failed to move $FEATURE_BRANCH to the merged result, which is safe on $STAGING_BRANCH; currently on $(current_branch)"
    git branch -q -D "$STAGING_BRANCH"

    echo "$1"
    if branch_exists "$BACKUP_BRANCH"; then
        echo "Backup: $BACKUP_BRANCH"
        echo "Undo:   git reset --hard $BACKUP_BRANCH"
    fi
    if [ -t 1 ]; then
        echo
        echo "Next steps:"
        echo "  View commits    git log"
        echo "  Push to remote  git push --force-with-lease"
    fi
}

do_rebase() {
    [ -n "$TARGET_BRANCH" ] || usage_error "missing target branch"
    TARGET_BRANCH=${TARGET_BRANCH#origin/}

    local current
    current=$(current_branch)
    case "$current" in
        "${BRANCH_PREFIX}staging/"?*)
            die "a rebase of ${current#"${BRANCH_PREFIX}staging/"} is paused on $current; run '${SELF}${PREFIX_ARG} --continue' or '${SELF}${PREFIX_ARG} --abort' first"
            ;;
    esac

    if [ -z "$FEATURE_BRANCH" ]; then
        [ -n "$current" ] || die "HEAD is detached; check out a branch or pass -b <branch>"
        FEATURE_BRANCH=$current
    fi
    case "$FEATURE_BRANCH" in
        "${BRANCH_PREFIX}staging/"*|"${BRANCH_PREFIX}backup/"*)
            die "$FEATURE_BRANCH is a generated branch; check out the branch you want to rebase, or pass -b <branch>"
            ;;
    esac
    branch_exists "$FEATURE_BRANCH" || die "branch $FEATURE_BRANCH does not exist locally"
    set_branch_names

    merge_in_progress && die "a merge is in progress; finish or abort it first"
    tree_dirty && die "tracked files have uncommitted changes; commit or stash them first, because the rebase ends in 'git reset --hard'"

    # a branch named e.g. _staging blocks creating _staging/<feature>
    local kind
    for kind in staging backup; do
        branch_exists "${BRANCH_PREFIX}${kind}" && \
            die "branch ${BRANCH_PREFIX}${kind} blocks creating ${BRANCH_PREFIX}${kind}/<branch>; remove it with: git branch -D ${BRANCH_PREFIX}${kind}"
    done

    echo "Rebasing $FEATURE_BRANCH with origin/$TARGET_BRANCH"

    # Fetch before touching any branch, so a failure here leaves everything as it was
    git fetch -q origin || die "failed to fetch from origin"
    git rev-parse -q --verify "refs/remotes/origin/$TARGET_BRANCH" > /dev/null || \
        die "target branch origin/$TARGET_BRANCH does not exist"

    # Back up the feature branch, replacing any earlier backup
    git checkout -q "$FEATURE_BRANCH" || die "failed to check out $FEATURE_BRANCH"
    git branch -q --no-track -f "$BACKUP_BRANCH" "$FEATURE_BRANCH" || die "failed to create backup branch $BACKUP_BRANCH"

    # Create the staging branch directly from the remote (worktree-safe: avoids checking out target)
    if branch_exists "$STAGING_BRANCH"; then
        git branch -q -D "$STAGING_BRANCH" || die "failed to remove leftover branch $STAGING_BRANCH"
    fi
    git checkout -q --no-track -b "$STAGING_BRANCH" "origin/$TARGET_BRANCH" || {
        cleanup_branches
        die "failed to create $STAGING_BRANCH from origin/$TARGET_BRANCH"
    }

    # Only offer the editor to a person at a terminal; it would hang anything else
    local merge_flags="--no-edit --no-stat"
    if [ -t 0 ] && [ -t 1 ]; then
        merge_flags="-e"
    fi
    if ! git merge $merge_flags -m "Rebase '$FEATURE_BRANCH' with '$TARGET_BRANCH'" "$FEATURE_BRANCH"; then
        if merge_in_progress; then
            report_paused
            exit $EXIT_CONFLICT
        fi
        cleanup_branches
        die "failed to merge $FEATURE_BRANCH onto origin/$TARGET_BRANCH"
    fi

    finish "Rebased $FEATURE_BRANCH with $TARGET_BRANCH."
}

do_continue() {
    require_paused

    if merge_in_progress; then
        if [ -n "$(git diff --name-only --diff-filter=U)" ]; then
            report_paused
            exit $EXIT_CONFLICT
        fi
        git diff --quiet || \
            die "tracked files have unstaged changes; stage them with 'git add <file>' or discard them, then run --continue again"
        # MERGE_MSG carries the message; strip the '# Conflicts:' comments git appended
        git commit -q --no-edit --cleanup=strip || \
            die "failed to commit the merge; fix the problem above, then run --continue again"
    else
        tree_dirty && die "tracked files have uncommitted changes on $STAGING_BRANCH; commit or discard them, then run --continue again"
        git merge-base --is-ancestor "$FEATURE_BRANCH" "$STAGING_BRANCH" || \
            die "$STAGING_BRANCH does not contain $FEATURE_BRANCH, so the merge was never completed; run --abort and start again"
    fi

    finish "Rebased $FEATURE_BRANCH."
}

do_abort() {
    require_paused

    if merge_in_progress; then
        git merge --abort || die "failed to abort the merge on $STAGING_BRANCH"
    elif tree_dirty; then
        die "tracked files have uncommitted changes on $STAGING_BRANCH; commit or discard them, then run --abort again"
    fi

    cleanup_branches || exit $EXIT_FAIL
    echo "Rebase aborted. $FEATURE_BRANCH is unchanged."
}

do_delete() {
    local ref name reply
    local branches=()

    while IFS= read -r ref; do
        ref=${ref#refs/heads/}
        case "$ref" in
            "${BRANCH_PREFIX}backup/"?*) ;;
            *) continue ;;
        esac
        name=${ref#"${BRANCH_PREFIX}backup/"}
        if [[ $name =~ ^($DELETE_PATTERN) ]]; then
            branches+=("$ref")
        fi
    done < <(git for-each-ref --format='%(refname)' "refs/heads/${BRANCH_PREFIX}backup")

    if [ ${#branches[@]} -eq 0 ]; then
        echo "No backup branches match ${BRANCH_PREFIX}backup/${DELETE_PATTERN}"
        exit 0
    fi

    echo "Backup branches matching ${BRANCH_PREFIX}backup/${DELETE_PATTERN}:"
    printf '  %s\n' "${branches[@]}"

    if [ -z "$ASSUME_YES" ]; then
        [ -t 0 ] || die "nothing deleted: there is no terminal to confirm on; pass -y to delete these branches" $EXIT_USAGE
        read -r -p "Delete ${#branches[@]} branch(es)? [y/N] " reply
        case "$reply" in
            y|Y|yes|YES) ;;
            *) echo "Nothing deleted."; exit 0 ;;
        esac
    fi

    git branch -D "${branches[@]}" || die "some branches could not be deleted"
}

# defaults
BRANCH_PREFIX=_
FEATURE_BRANCH=
TARGET_BRANCH=
DELETE_PATTERN=
ASSUME_YES=
MODE=rebase

# get opts
while [ $# -gt 0 ]; do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;
        -b)
            [ $# -ge 2 ] || usage_error "-b needs a branch name"
            FEATURE_BRANCH=$2
            shift 2
            ;;
        -p)
            [ $# -ge 2 ] || usage_error "-p needs a prefix"
            BRANCH_PREFIX=$2
            shift 2
            ;;
        -D)
            [ $# -ge 2 ] || usage_error "-D needs a pattern"
            MODE=delete
            DELETE_PATTERN=$2
            shift 2
            ;;
        -y|--yes)
            ASSUME_YES=1
            shift
            ;;
        --continue)
            MODE=continue
            shift
            ;;
        --abort)
            MODE=abort
            shift
            ;;
        -*)
            usage_error "unknown option: $1"
            ;;
        *)
            [ -z "$TARGET_BRANCH" ] || usage_error "unexpected argument: $1"
            TARGET_BRANCH=$1
            shift
            ;;
    esac
done

if [ "$MODE" != rebase ] && { [ -n "$TARGET_BRANCH" ] || [ -n "$FEATURE_BRANCH" ]; }; then
    usage_error "a target branch and -b cannot be combined with --continue, --abort or -D"
fi

# repeated in printed commands when the prefix is not the default
PREFIX_ARG=
if [ "$BRANCH_PREFIX" != "_" ]; then
    PREFIX_ARG=" -p $(printf '%q' "$BRANCH_PREFIX")"
fi

# git repo check (works in both regular repos and worktrees)
[ "$(git rev-parse --is-inside-work-tree 2> /dev/null)" = "true" ] || die "current directory is not inside a git work tree"
cd "$(git rev-parse --show-toplevel)" || die "failed to enter the repository root"

case "$MODE" in
    rebase)   do_rebase ;;
    continue) do_continue ;;
    abort)    do_abort ;;
    delete)   do_delete ;;
esac

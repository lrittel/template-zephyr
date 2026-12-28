#!/usr/bin/env bash
# Check that `copier update` does not touch the applications of a project.
# Works on a clone, so the given project is not modified.
set -euo pipefail

PROJECT="$(cd "$1" && pwd)"
TEMPLATE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT
CLONE="$WORK_DIR/firmware"

# Commits everything, including staged and untracked files of the project.
commit_all() {
    git -C "$CLONE" add --all
    git -C "$CLONE" -c user.name=test -c user.email=test@example.com \
        -c commit.gpgsign=false commit --quiet --no-verify -m "$1"
}

mkdir "$CLONE"
git -C "$PROJECT" ls-files -z --cached --others --exclude-standard |
    tar -C "$PROJECT" --null --files-from=- -cf - | tar -C "$CLONE" -xf -
git -C "$CLONE" init --quiet
# Projects generated from uncommitted template changes refer to a temporary commit
# that no longer exists.
sed -i -e "s|^_src_path:.*|_src_path: $TEMPLATE|" \
    -e "s|^_commit:.*|_commit: $(git -C "$TEMPLATE" rev-parse HEAD)|" \
    "$CLONE/.copier-answers.yml"
just --justfile "$CLONE/Justfile" new-app update-test
echo "/* local change */" >> "$CLONE/apps/update-test/src/main.c"
commit_all "test: initial commit"
EXPECTED="$(git -C "$CLONE" rev-parse HEAD:apps)"

copier update --trust --defaults --vcs-ref HEAD "$CLONE"

git -C "$CLONE" add --all
ACTUAL="$(git -C "$CLONE" rev-parse "$(git -C "$CLONE" write-tree):apps")"
if [ "$EXPECTED" != "$ACTUAL" ]; then
    echo "error: copier update changed apps/:" >&2
    git -C "$CLONE" diff --cached --stat HEAD -- apps >&2
    exit 1
fi
echo "copier update left apps/ untouched."

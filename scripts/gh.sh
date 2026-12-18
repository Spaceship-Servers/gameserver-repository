#!/bin/bash
# written by sappho.io
set -euo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
source "${SCRIPT_DIR}/helpers.sh"

gh_origin="git@github.com:Spaceship-Servers/gameserver-repository.git"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

# gitlab drops the key's trailing newline, which ssh can't load
( umask 077; { tr -d '\r' < "${GH_DEPLOY_KEY}"; echo; } > "${work}/key" )
export GIT_SSH_COMMAND="ssh -i ${work}/key -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes"

info "-> cloning"
GIT_LFS_SKIP_SMUDGE=1 git clone --single-branch -b master --no-checkout "${CI_REPOSITORY_URL}" "${work}/repo"
cd "${work}/repo"
git lfs install --local --skip-smudge
git config lfs.allowincompletepush true
git lfs fetch --all origin || warn "-> some lfs objects are missing"

printf '%s\n' 'regex:(?i)private' 'regex:(?i)tokens' 'regex:(?i)databases' 'discord.cfg' > "${work}/paths.txt"

info "-> stripping"
git filter-repo --force --preserve-commit-hashes \
    --strip-blobs-bigger-than 100M \
    --invert-paths --paths-from-file "${work}/paths.txt" --use-base-name \
    --replace-text "${SCRIPT_DIR}/gh-replace.txt"

info "-> scanning"
gitleaks detect --log-opts="--all -m" --config "${SCRIPT_DIR}/gitleaks.toml" --redact --verbose --no-banner

ok "-> pushing"
git push "${gh_origin}" HEAD:master --force

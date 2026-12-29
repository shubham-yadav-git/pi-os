#!/bin/bash
# Runs on your own computer: fetches the Pi's newest nightly backup, checks it, keeps the last few.
# Settings come from ~/.config/pios/pull.env: HOSTS, SSH_USER, SSH_KEY, KNOWN_HOSTS, DEST, KEEP, MAX_MB
set -euo pipefail
umask 077
# shellcheck disable=SC1090
. "${PULL_ENV:-$HOME/.config/pios/pull.env}"
: "${HOSTS:?}" "${SSH_USER:?}" "${SSH_KEY:?}" "${KNOWN_HOSTS:?}" "${DEST:?}" "${KEEP:?}" "${MAX_MB:?}"
[[ $KEEP =~ ^[1-9][0-9]*$ && $MAX_MB =~ ^[1-9][0-9]*$ ]] || { echo "KEEP and MAX_MB must be numbers above 0"; exit 1; }
log() { echo "$(date '+%F %T') $*"; }
mkdir -p "$DEST"; cd "$DEST"
lock=.lock
find . -maxdepth 1 -name "$lock" -mmin +120 -exec rmdir {} \;
mkdir "$lock" 2>/dev/null || exit 0
trap 'rm -rf "$DEST/.partial"; rmdir "$DEST/$lock"' EXIT
copies() { find . -mindepth 1 -maxdepth 1 -type d -name '20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]_[0-9][0-9][0-9][0-9]' | sed 's|^\./||' | sort; }
used_kb() { du -sk . | cut -f1; }
drop_oldest() { local old; old=$(copies | head -1); [ -n "$old" ] || return 1; rm -rf "./$old"; log "removed old copy $old"; }
warn_if_old() {
    [ -z "$(find . -mindepth 1 -maxdepth 1 -type d -name '20*' -mtime -3)" ] || return 0
    [ -z "$(find . -maxdepth 1 -name .warned -mtime -1)" ] || return 0
    touch .warned
    [ "$(uname)" != Darwin ] || osascript -e 'display notification "No new Pi backup for 3 days." with title "Pi backup"' || true
}
run() { ssh -n -i "$SSH_KEY" -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=6 -o ServerAliveInterval=15 \
    -o StrictHostKeyChecking=yes -o UserKnownHostsFile="$KNOWN_HOSTS" "$SSH_USER@$host" "$1"; }
new=
for host in $HOSTS; do
    new=$(run 'sudo ls /data/backups' 2>/dev/null | grep -E '^20[0-9]{2}-[0-9]{2}-[0-9]{2}_[0-9]{4}$' | sort | tail -1) && [ -n "$new" ] && break
done
[ -n "$new" ] || { warn_if_old; exit 0; }     # Pi not reachable now; the next run tries again
if [ ! -d "$new" ]; then
    rm -rf .partial
    need=$(run "sudo du -sk --apparent-size /data/backups/$new" | cut -f1); need=$((need + 5120))
    max=$((MAX_MB * 1024))
    # Make room first, so the folder stays under the limit even while copying, but always
    # keep the last good copy. If the new one cannot fit beside it, delete nothing.
    last=$(copies | tail -1); last_kb=0; [ -z "$last" ] || last_kb=$(du -sk "$last" | cut -f1)
    if [ $((last_kb + need)) -gt "$max" ]; then
        log "$new needs $((need / 1024)) MB and would pass the $MAX_MB MB limit, not copied"; warn_if_old; exit 1
    fi
    while [ $(( $(used_kb) + need )) -gt "$max" ] && [ "$(copies | wc -l)" -gt 1 ]; do drop_oldest; done
    mkdir .partial
    run "sudo tar -C /data/backups/$new -cf - ." | head -c $((need * 1024 + 10485760)) | tar -C .partial -xf -
    ( cd .partial && shasum -a 256 --status -c SHA256SUMS ) || { log "copy of $new is damaged, dropped"; warn_if_old; exit 1; }
    touch .partial; mv .partial "$new"
    log "copied $new ($(du -sh "$new" | cut -f1 | tr -d ' ')) from $host"
fi
while [ "$(copies | wc -l)" -gt "$KEEP" ]; do drop_oldest; done
warn_if_old

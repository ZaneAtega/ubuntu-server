INFO="$(date '+%Y-%m-%d %H:%M:%S')"$'\n'"$(df -h / | tail -n 1)"
LOG_FILES=('/var/log/inodes.log' '/var/log/file-sizes.log' '/var/log/du.log')

if (( $(awk 'NR==2 {gsub(/%/, "", $5); print $5}' <<< "$INFO") < 90 )); then
    for FILE in "${LOG_FILES[@]}"; do
        echo "$INFO" >> "$FILE"
    done
    exit 0
fi

EXCLUDE_DIRS=('*/wp-content/uploads' '*/profile-picture' '/usr/src/linux-headers-*/include/config' '/var/lib/dpkg/info' '/usr/share/man')

DU="--separate-dirs \
    --one-file-system \
    $(printf " --exclude='%s'" "${EXCLUDE_DIRS[@]}") \
    /"

DEV_NULL_SORT_HEAD='2>/dev/null | sort -rn | head -100'

{
    echo "$INFO"
    eval "du --inodes $DU $DEV_NULL_SORT_HEAD"
} >> "${LOG_FILES[0]}"

EXCLUDE_FILES=(
    '/swapfile'
    '/var/lib/mysql/*/wp_*.ibd'
    '/var/lib/mysql/*/FTS_*.ibd'
    '/www/backups/*.zip'
    '/www/wwwroot/*/sitemap-*.xml'
    '/var/log/nginx/access.*'
)

{
    echo "$INFO"

    eval "find / \
        -xdev \
        -type f \
        $(printf " -not -path '%s/*'" "${EXCLUDE_DIRS[@]}") $(printf " -not -path '%s'" "${EXCLUDE_FILES[@]}") \
        -printf '%s %p\n' \
        $DEV_NULL_SORT_HEAD |
        numfmt --field=1 --to=iec-i --suffix=B"
} >> "${LOG_FILES[1]}"

{
    echo "$INFO"
    eval "du $DU $(printf " --exclude='%s'" "${EXCLUDE_FILES[@]}") $DEV_NULL_SORT_HEAD"
} >> "${LOG_FILES[2]}"

# */5 * * * * /bin/bash /www/source/storage_usage.sh
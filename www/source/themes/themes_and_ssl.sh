ALL=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        -a|--all)
            ALL=true
            shift
            ;;
    esac
done

OUTPUT='/www/source/themes/all-themes.zip'
rm -f "$OUTPUT"

TMP_DIR=$(mktemp -d)

for site in /www/wwwroot/*; do
    name=$(basename "$site")

    if [[ "$ALL" != true && "$name" != *hentai* && "$name" != *haven* ]]; then
        continue
    fi

    mkdir -p "$TMP_DIR/$name/wp-content"
    cp -r "$site/wp-content/themes" "$TMP_DIR/$name/wp-content/"
done

cd "$TMP_DIR" || exit 1
zip -r "$OUTPUT" .

rm -rf "$TMP_DIR"

cp -aL /etc/letsencrypt/live/. '/www/source/etc letsencrypt live/'
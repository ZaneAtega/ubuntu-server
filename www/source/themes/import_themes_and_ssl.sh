unzip -q /www/source/themes/all-themes.zip -d /tmp/all-themes

for site in /www/wwwroot/*; do
    rsync -av --delete "/tmp/all-themes/$(basename "$site")/wp-content/themes/" "$site/wp-content/themes"
done

rm -rf /tmp/all-themes

cp -a '/www/source/etc letsencrypt/.' /etc/letsencrypt/
rm -f /etc/letsencrypt/live/*/*

for dir in /etc/letsencrypt/archive/*/; do
    name=$(basename "$dir")
    live="/etc/letsencrypt/live/$name"

    n=$(find "$dir" -maxdepth 1 -name 'cert*.pem' -printf '%f\n' |
        sed -n 's/^cert\([0-9]\+\)\.pem$/\1/p' |
        sort -n | tail -1)

    for file in cert chain fullchain privkey; do
        ln -s "../../archive/$name/${file}${n}.pem" "$live/$file.pem"
    done
done
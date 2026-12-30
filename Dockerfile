FROM mariadb:11.8
# Copié dans l'image : un montage depuis Windows serait ignoré (fichier "world-writable")
COPY --chmod=0644 config/galera.cnf /etc/mysql/conf.d/galera.cnf

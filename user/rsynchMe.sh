#!/bin/bash

# if copying files from a shared folder on a VM:
# $ cp -rp OpticalPhotons ~/Desktop/
# $ chown -R ${USER}:${USER} *
# $ find . -type d -exec chmod 750 {} \;
# $ find . -type f -exec chmod 640 {} \;
# $ find . -type f -name "*.sh" -exec chmod 750 {} \;

LocalPath=${PWD}
ServerPath=/DATA/backups/${USER}/`basename ${LocalPath}`
ServerName=svpvclus05.cnao.group

# PUSH over ssh (-n: dry-run)
rsync -avzhP ${LocalPath}/ ${USER}@${ServerName}:${ServerPath}

# PULL over ssh (-n: dry-run)
# rsync -avzhP -n ${USER}@${ServerName}:${ServerPath}/ ${LocalPath}

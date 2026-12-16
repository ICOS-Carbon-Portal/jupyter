#!/bin/bash

# Clone the practicals as root, so the token never reaches jovyan.
REPO=git.wur.nl/peter050/hyytiala-practicals.git
DEST=/home/jovyan/education/hyytiala-practicals
mkdir -p /home/jovyan/education
if [ ! -d "$DEST/.git" ]; then
    if [ -n "$HYYTIALA_TOKEN" ]; then
        git clone "https://oauth2:${HYYTIALA_TOKEN}@${REPO}" "$DEST"
        git -C "$DEST" remote set-url origin "https://${REPO}"
    else
        git clone "https://${REPO}" "$DEST"
    fi
fi
unset HYYTIALA_TOKEN
chown -R jovyan:users /home/jovyan/education

su - jovyan <<'EOF'
echo "Today is " `date`
mkdir -p /home/jovyan/education/Summer-school/build/MODEL
mkdir -p /home/jovyan/education/Summer-school/build/MODEL_ext
ln -s /home/jovyan/education/hyytiala-practicals/EXERCISES -t /home/jovyan/education/Summer-school/.
ln -s /home/jovyan/education/hyytiala-practicals/MEASUREMENTS -t /home/jovyan/education/Summer-school/.
rsync -auv /home/jovyan/education/hyytiala-practicals/MODEL/ /home/jovyan/education/Summer-school/build/MODEL/
rsync -auv /home/jovyan/education/hyytiala-practicals/MODEL_ext/ /home/jovyan/education/Summer-school/build/MODEL_ext/

cd /home/jovyan/education/Summer-school/build/MODEL && make clean && make
cd /home/jovyan/education/Summer-school/build/MODEL_ext && make clean && make

cd /home/jovyan/education/Summer-school/build/MODEL_ext
./MOGUNTIA < basefunct_gl
./MOGUNTIA < basefunct_nh
./MOGUNTIA < basefunct_tr
./MOGUNTIA < basefunct_sh
./MOGUNTIA < basefunct_base
echo "Done"
EOF


# Run the original entry point script.
exec /usr/local/bin/start-notebook.sh "$@"

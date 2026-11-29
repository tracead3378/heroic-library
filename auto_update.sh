#!/bin/bash
cd /home/RJizzo/heroic-github || exit 1
/usr/bin/python3 /home/RJizzo/heroic-github/update_library.py
git add -A
if ! git diff --cached --quiet; then
git commit -m "Automated daily local library refresh (Epic, GOG, Prime)"
fi
git pull --rebase origin main && git push

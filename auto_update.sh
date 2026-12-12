#!/bin/bash

cd /home/RJizzo/heroic-github || exit 1

# Clear any leftover rebase state from an interrupted run
rm -rf .git/rebase-merge .git/rebase-apply

# Ensure we are on main
git checkout -q main || exit 1

# Run the library update script
/usr/bin/python3 /home/RJizzo/heroic-github/update_library.py || exit 1

# Stage all changes and commit before rebasing
git add -A
if ! git diff --cached --quiet; then
    git commit -m "Automated daily local library refresh (Epic, GOG, Prime)" || exit 1
fi

# Pull with rebase; if index.html conflicts, take remote index.html and continue
if ! git pull --rebase origin main; then
    if git diff --name-only --diff-filter=U | grep -q "^index.html$"; then
        git checkout --theirs index.html && git add index.html
        GIT_EDITOR=true git rebase --continue || {
            git rebase --abort
            exit 1
        }
    else
        git rebase --abort
        exit 1
    fi
fi

git push

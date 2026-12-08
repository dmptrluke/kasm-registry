#!/bin/sh
set -eu

DEFAULT=$(git remote show origin | sed -n '/HEAD branch/s/.*: //p')

mkdir base
cat > base/index.html << HTML
<meta http-equiv="refresh" content="0; url=./$DEFAULT/">
HTML
touch base/.nojekyll

git fetch --all
BRANCHES=$(git branch --remotes --format '%(refname:lstrip=3)' | grep -E '^[0-9]+\.[0-9]+$')
printf 'Schema branches:\n%s\n' "$BRANCHES"
for BRANCH in $BRANCHES; do
    echo "$BRANCH" >> base/versions.txt
    git checkout "$BRANCH"
    node processing
    cp -a public/. process
    sed -i "s/1.0/$BRANCH/" site/next.config.js
    npm run deploy --prefix site
    cp -a process/. public/
    rm -rf process
    git restore site/next.config.js
    mv public "base/$BRANCH"
    cp "base/$BRANCH/favicon.ico" base/favicon.ico
done

mv base public

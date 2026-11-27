#!/bin/zsh
# Undo everything the walkthrough installs, so it can be replayed from step 1.
cd "$(dirname "$0")"
volta uninstall semver 2>/dev/null
mise unuse -g npm:cowsay 2>/dev/null
mise uninstall npm:cowsay --all 2>/dev/null
for p in mise-demo/proj-a mise-demo/proj-b; do
  (cd $p && mise exec -- npm uninstall -g cowsay >/dev/null 2>&1)
done
rm -rf ~/.local/share/mise/installs/npm-cowsay
echo "reset done (downloaded node versions are kept as cache)"

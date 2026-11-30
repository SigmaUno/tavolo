#!/bin/bash
# Write Casks/tavolo.rb for $VERSION / $SHA256 into the tap repo and push it.
# Also used locally by scripts/setup-release.sh to create the first cask.
# The cask has no `auto_updates`, so `brew upgrade` updates Tavolo too; the app
# itself updates in place through Sparkle.
set -euo pipefail
: "${VERSION:?}" "${SHA256:?}" "${TAP_REPO:?}" "${TAP_TOKEN:?}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git clone -q "https://x-access-token:${TAP_TOKEN}@github.com/${TAP_REPO}.git" "$work/tap"
mkdir -p "$work/tap/Casks"
cat > "$work/tap/Casks/tavolo.rb" <<EOF
cask "tavolo" do
  version "$VERSION"
  sha256 "$SHA256"

  url "https://github.com/SigmaUno/tavolo/releases/download/v#{version}/Tavolo-#{version}-arm64.dmg"
  name "Tavolo"
  desc "Fast, native, keyboard-driven database client"
  homepage "https://github.com/SigmaUno/tavolo"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Tavolo.app"

  zap trash: [
    "~/Library/Application Support/tavolo",
    "~/Library/Caches/ai.reyz.tavolo",
    "~/Library/HTTPStorages/ai.reyz.tavolo",
    "~/Library/Preferences/ai.reyz.tavolo.plist",
    "~/Library/Saved Application State/ai.reyz.tavolo.savedState",
  ]
end
EOF
cd "$work/tap"
git add Casks/tavolo.rb
if git diff --cached --quiet; then
  echo "cask: already at $VERSION"
  exit 0
fi
git -c user.name="tavolo-release" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit -q -m "tavolo $VERSION"
git push -q origin HEAD
echo "cask: tavolo $VERSION pushed to $TAP_REPO"

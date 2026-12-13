#!/usr/bin/env bash
# Build the kit for one platform and check that ocr starts and the skill
# is in place.
# Usage: smoke-test.sh <open-code-review-version> [platform]
set -euo pipefail

version=$1
platform=${2:-linux/amd64}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

docker buildx build ./kit -f ./kit/sbx-open-code-review.yaml \
  --platform "$platform" --build-arg "version=$version" \
  --output "type=tar,dest=$tmp/kit.tar"

# The kit is an overlay with no shell of its own, so unpack it onto the
# same distro the sandbox base uses and run it as the sandbox user.
docker run --rm --platform "$platform" -v "$tmp/kit.tar:/kit.tar:ro" debian:trixie-slim sh -c '
  useradd -m -u 1000 agent
  tar -xf /kit.tar -C /
  su agent -c "ocr --version && ocr delegate --help >/dev/null \
    && grep -m1 ^name: /opt/open-code-review/skills/open-code-review-delegate/SKILL.md"
' | tee "$tmp/out"

grep -qF "open-code-review v$version " "$tmp/out"
grep -qxF "name: open-code-review-delegate" "$tmp/out"
grep -qF " $platform" "$tmp/out"

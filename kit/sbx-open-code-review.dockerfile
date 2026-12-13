# syntax=docker/dockerfile:1
FROM debian:trixie-slim AS build
ARG OCR_VERSION
ARG TARGETARCH
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# The release binary is a static Go build, so it needs no libraries from
# this image. Check it against the release's own checksum file.
WORKDIR /tmp/ocr
RUN base="https://github.com/alibaba/open-code-review/releases/download/v${OCR_VERSION}" \
 && bin="opencodereview-linux-${TARGETARCH}" \
 && curl -fsSLO "${base}/${bin}" \
 && curl -fsSLO "${base}/sha256sum.txt" \
 && grep " ${bin}\$" sha256sum.txt | sha256sum -c - \
 && install -D -m 0755 "${bin}" /out/usr/local/bin/ocr

# Take the skill from the same tag as the binary so the two always match.
# Copy the whole directory, because a skill may ship files next to SKILL.md.
RUN mkdir -p src /out/opt/open-code-review/skills \
 && curl -fsSL "https://github.com/alibaba/open-code-review/archive/refs/tags/v${OCR_VERSION}.tar.gz" \
  | tar -xz -C src --strip-components=1 \
 && cp -a src/skills/open-code-review-delegate /out/opt/open-code-review/skills/

# Ship only what this kit adds.
FROM scratch
COPY --from=build /out /

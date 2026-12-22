# sbx-open-code-review

[Open Code Review](https://github.com/alibaba/open-code-review) mixin kit for [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/) (sbx).

Add the kit to a sandbox and the agent can review code with `ocr` in delegate mode. `ocr` picks the files and the rules, and the agent does the review. It needs no API key and no extra network access.

## Use

```sh
sbx run claude --kit docker.io/azhukaudev/sbx-open-code-review:1.14.16
```

The kit works with `claude`, `codex`, and `shell`. It needs `sbx` 0.48 or newer.

The kit does three things:

- It puts `ocr` on `PATH`.
- It adds the upstream `open-code-review-delegate` skill to the agent's skills. The skill comes from the same release as `ocr`.
- It adds a note to the agent's instructions to review in delegate mode and where to find the skill.

A sandbox with no skills directory, such as `shell`, gets no skill. The file is still at `/opt/open-code-review/skills/open-code-review-delegate/SKILL.md`, and the note points to it. A sandbox that already has a skill named `open-code-review-delegate` keeps its own.

The kit does not set up `ocr review`, which calls its own LLM. For that, give `ocr` a provider key and allow the provider's hosts with `sbx policy allow network`.

## Build locally

```sh
sbx kit validate ./kit
sbx create shell --name ocr-test --kit ./kit .
sbx exec ocr-test -- ocr --version
sbx rm -f ocr-test
```

## Releases

Two GitHub Actions workflows do the releases:

- **Bump Open Code Review** runs daily. When upstream has a newer release, it smoke-tests the kit with it and opens a PR that bumps the version here.
- **Release kit** runs when `kit/` changes on `main`. It smoke-tests, then pushes `<version>` and `latest` for `linux/amd64` and `linux/arm64`.

To release, merge the bump PR.

The release workflow never moves a published version tag. It skips a kit change that keeps the same Open Code Review version.

To run the workflows in your own fork, set up three things once:

- In `.github/workflows/release.yml`, change `IMAGE` and the login `username` to your Docker Hub account.
- Add a repo secret named `DOCKERHUB_TOKEN`. Its value is a Docker Hub access token for that account with Read & Write access.
- In the repo settings, open Actions, then General, and turn on "Allow GitHub Actions to create and approve pull requests".

### By hand

```sh
docker login
docker buildx create --name kit-builder --driver docker-container --bootstrap
docker buildx build --builder kit-builder ./kit -f ./kit/sbx-open-code-review.yaml \
  --platform linux/amd64,linux/arm64 --provenance=mode=min --push \
  -t docker.io/<account>/sbx-open-code-review:1.14.16 \
  -t docker.io/<account>/sbx-open-code-review:latest
```

To build another Open Code Review version without editing files, add `--build-arg version=<x.y.z>` and use the same version in the tag.

## License

This kit is [MIT](LICENSE). Open Code Review and its skill are Apache-2.0.

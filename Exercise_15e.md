# 15e - Docker in CI/CD

## Task 1: Dockerfile for the app

Expected output before running the image:

```text
Sum:  3
loose comparison
Such a baby!
```

- `npm ci --omit=dev` installs the locked production dependencies without development tools such as ESLint, Prettier and Mocha. This reduces the image size.
- `.dockerignore` excludes node_modules, tests, Git metadata, logs, local configuration and environment files from the build context. This avoids unnecessary files and reduces the chance of sending secrets to the builder.
- `USER node` runs the application without root privileges, reducing the impact of security issues.
- `node:22.22.0-slim` specifies a particular Node.js patch release rather than the moving major-version tag. A digest would additionally make the base image immutable.

Local commands (in Exercise2):

```bash
docker build -t m324-app:local .
docker run --rm m324-app:local
```

Local result: pending verification.

## Task 2: Docker Hub account and token

A GitHub Actions variable stores non-sensitive configuration, for example a Docker Hub username. A secret stores sensitive values such as an access token, is encrypted and is normally masked in workflow logs.

If an access token leaks, revoke it immediately, create a replacement, update the GitHub secret and review Docker Hub activity.

The repository is called m324-app. Create a Read & Write access token with an expiration date and configure DOCKERHUB_USERNAME as a repository variable and DOCKERHUB_TOKEN as a secret. Never commit the token.

Docker Hub configuration: repository variable and secret have not yet been configured.

## Task 3: Build and push in the workflow

`needs: quality-gate` makes the Docker job depend on successful linting, formatting and unit tests. If a check fails, the Docker job is skipped.

Pull requests only build the image because they may contain unreviewed code. Only a successful push to main publishes the image. Both latest and the full commit SHA are used as tags. The SHA identifies the source revision. Pull requests can use the local-only namespace m324-local until the actual Docker Hub username is configured.

The script stops on errors with `set -euo pipefail` and validates its environment variables. `--password-stdin` passes the token without putting it in the command-line arguments.

The actions are pinned to full commit SHAs corresponding to checkout v4.2.2 and setup-node v4.4.0. Both jobs have only contents: read permissions.

Local build-only test (Git Bash, from the repository root):

```bash
export DOCKERHUB_USERNAME=m324-local
export EVENT_NAME=pull_request
export COMMIT_SHA="$(git rev-parse HEAD)"
bash scripts/docker-publish.sh
```

Verification:
- Local script control flow: checked with a mock Docker command; pull requests only build, and pushes call login, push both tags and logout. A real local Docker build remains pending.
- PR build without push: successful ([CI run](https://github.com/killi-source/M324_Kevin_Illi/actions/runs/50274750386)).
- Failed test skips Docker job: verified by temporarily expecting 4 instead of 3 in the sum test. The quality gate failed and the Docker job was skipped ([CI run](https://github.com/killi-source/M324_Kevin_Illi/actions/runs/50274989654)).
- The original unit test was restored and both jobs passed again ([CI run](https://github.com/killi-source/M324_Kevin_Illi/actions/runs/50275181694)).
- Successful main workflow URL: pending.
- Docker Hub repository and tags: pending.

## Task 4: Pull and run the published image

```bash
docker pull USERNAME/m324-app:COMMIT_SHA
docker run --rm USERNAME/m324-app:COMMIT_SHA
```

Result: pending publication and verification.

## Task 5.1: Development environment

Docker Compose uses node:22-slim with /app as the working directory. A bind mount exposes the local code, and a separate named volume stores node_modules. Dependencies are installed with npm ci before starting node --watch index.js.

```bash
docker compose -f compose.dev.yaml up -d
docker compose -f compose.dev.yaml logs -f app
```

Result: pending local verification.

## Task 5.2: Automatic restart

A development-only interval keeps Node.js running continuously. Watch mode restarts the application after index.js is saved. The production image exits normally after printing its output. Add another console.log in the local IDE and observe the logs.

Result: pending local verification.

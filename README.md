
# Portfolio API

Backend API for the Portfolio Platform, built using Python and FastAPI.

This repository contains the independently executable backend application for the Portfolio Platform. The platform is being developed incrementally to demonstrate software engineering, system design, automation, security, and cloud-native development practices.

## 1. Current Implementation

The API currently includes:

- A minimal FastAPI application.
- A root endpoint (`GET /`) returning `{"message": "Portfolio API"}`.
- Environment configuration and validation during application startup.
- Automated tests covering configuration, startup, and endpoint behavior.
- Reproducible Python dependency management using `uv` and a committed lockfile.
- Docker containerization using a multi-stage build.
- Runtime dependency isolation and non-root container execution.

**Not implemented yet:** Authentication, database persistence, business APIs, background processing integration, cross-service Docker Compose integration, or deployment.

These capabilities will be introduced through their respective Jira work items.

## 2. Prerequisites

The following tools are needed depending on the execution method.

| Tool | Required Version | Purpose |
|---|---|---|
| Git | Recent supported version | Clone and manage the repository |
| Python | 3.13 or newer | Local application runtime |
| uv | Recent compatible version | Local Python installation, virtual environments, and dependency management |
| Docker | Recent supported version with Docker Engine | Build and run the API container |
| curl | Optional | Test HTTP endpoints |

Python and uv are required for the local development workflow.

Docker is required for containerized execution. When using Docker, Python and uv do not need to be installed separately on the host machine because the Docker build supplies the necessary runtime and dependency-management tools.

Python can be installed and managed through `uv`, so a separate system-wide Python installation is not mandatory.

### 2.1 Installing prerequisites

**macOS**

If Homebrew is installed:

```bash
brew install git uv
```

Install Python 3.13 through uv:

```bash
uv python install 3.13
```

Homebrew installation instructions: https://brew.sh/

For containerized execution, install Docker Desktop:

https://docs.docker.com/desktop/setup/install/mac-install/

**Linux**

Install Git using your distribution's package manager.

Install uv using the official instructions:

https://docs.astral.sh/uv/getting-started/installation/

Then install Python:

```bash
uv python install 3.13
```

For containerized execution, install Docker Engine:

https://docs.docker.com/engine/install/

**Windows**

Install Git and uv using their official installation instructions.

Git: https://git-scm.com/install/

uv: https://docs.astral.sh/uv/getting-started/installation/

Then install Python:

```powershell
uv python install 3.13
```

For containerized execution, install Docker Desktop:

https://docs.docker.com/desktop/setup/install/windows-install/

### 2.2 Verify prerequisites

For local development, confirm the required tools are accessible:

```bash
git --version
uv --version
uv python list --only-installed
```

The installed Python list should include a compatible Python 3.13+ interpreter.

For containerized execution, verify Docker:

```bash
docker --version
docker info
```

Docker Engine must be running before building or starting containers.

**Platform validation:** The current setup has been tested on macOS. Linux and Windows installation guidance is provided for portability but has not yet been independently validated.

## 3. Clone and Install

Clone the repository:

```bash
git clone https://github.com/Abishek2905/portfolio-api.git
cd portfolio-api
```

Install the project dependencies for local development:

```bash
uv sync --locked
```

This command:

- Uses the committed `uv.lock` dependency resolution.
- Creates the project virtual environment if necessary.
- Installs the application's required and development dependencies.
- Fails if the lockfile needs to be updated.

The project uses Python 3.13 or newer as specified in `pyproject.toml`.

`uv` manages the virtual environment automatically. Manual virtual-environment creation or activation is not required for the commands in this README.

For Docker-only execution, skip local dependency installation and follow Section 6.

## 4. Environment Configuration

The API uses the `PORTFOLIO_ENV` environment variable to identify its runtime environment.

| Value | Description |
|---|---|
| `development` | Local development |
| `test` | Automated testing |
| `production` | Production environment identifier |

### Default behavior

If `PORTFOLIO_ENV` is not defined, the application defaults to `development`.

The application also:

- Removes leading and trailing whitespace.
- Converts values to lowercase.
- Rejects unsupported or explicitly empty values with `ValueError`.

For example, `PORTFOLIO_ENV=" PRODUCTION "` is normalized to `production`.

### Setting the environment

On macOS or Linux:

```bash
PORTFOLIO_ENV=test uv run uvicorn app.main:app --host 127.0.0.1 --port 8000
```

On Windows PowerShell:

```powershell
$env:PORTFOLIO_ENV = "test"
uv run uvicorn app.main:app --host 127.0.0.1 --port 8000
```

When using Docker, pass environment variables when starting the container, as described in Section 6.4.

### Environment example file

The repository contains `.env.example`, documenting the supported configuration values.

**Important:** The application reads variables from the process environment using `os.getenv()`.

It does not automatically load `.env` or `.env.example`. Creating or copying either file alone will not change the environment used by the application.

Local environment files and credentials must not be committed to Git.

Selecting `PORTFOLIO_ENV=production` does not automatically provision production infrastructure or make the application production-ready.

## 5. Run the Application

Start the API locally:

```bash
uv run uvicorn app.main:app --host 127.0.0.1 --port 8000
```

For local development with automatic code reload:

```bash
uv run uvicorn app.main:app --reload
```

The application should start successfully and report the selected environment.

Open the root endpoint:

http://127.0.0.1:8000/

Expected JSON response:

```json
{
  "message": "Portfolio API"
}
```

Alternatively, from another terminal:

```bash
curl -i http://127.0.0.1:8000/
```

Expected HTTP status: `200 OK`.

Stop the application using `Ctrl+C`.

### Startup validation

Configuration validation occurs during the FastAPI application lifespan startup.

If `PORTFOLIO_ENV` contains an unsupported value, application startup fails rather than proceeding with an invalid configuration.

## 6. Run with Docker

The Portfolio API can be built and executed as a Docker container.

The Dockerfile uses a multi-stage build to separate dependency installation from the runtime environment.

The containerization implementation includes:

- Python 3.13 slim base image.
- Locked production dependency installation using uv.
- Separation of build and runtime stages.
- Exclusion of development dependencies.
- Non-root execution using a dedicated application user.
- Runtime environment configuration using `PORTFOLIO_ENV`.
- Localhost-only host port publishing for local development.

Run the following commands from the root of the `portfolio-api` repository, where the Dockerfile is located.

### 6.1 Build the Docker Image

Build the API image:

```bash
docker build -t portfolio-api:port13 .
```

The command:

- Uses the Dockerfile in the current directory.
- Assigns the image name `portfolio-api`.
- Assigns the image tag `port13`.
- Uses `.` as the Docker build context.

The Dockerfile copies `pyproject.toml` and `uv.lock` into the build stage and installs locked production dependencies.

The `.dockerignore` file excludes unnecessary local files from the build context, including virtual environments, local environment files, test files, Git metadata, and Python-generated artifacts.

Verify that the image was created:

```bash
docker images portfolio-api
```

The image can be reused across supported runtime environments without rebuilding it for each configuration value.

### 6.2 Run the Container

Start the API container:

```bash
docker run --rm --name portfolio-api-test -p 127.0.0.1:8000:8000 portfolio-api:port13
```

The command:

- Creates and starts a container using the `portfolio-api:port13` image.
- Assigns the container name `portfolio-api-test`.
- Maps host port `8000` to container port `8000`.
- Restricts the published host port to the loopback interface.
- Automatically removes the container when it exits.

The application listens on `0.0.0.0:8000` inside the container.

This allows Uvicorn to accept connections through the container's network interfaces.

Docker publishes the container port to `127.0.0.1:8000` on the host machine.

Open the API in a browser:

http://127.0.0.1:8000/

Expected JSON response:

```json
{
  "message": "Portfolio API"
}
```

Alternatively, use curl from another terminal:

```bash
curl -i http://127.0.0.1:8000/
```

Expected HTTP status:

```text
200 OK
```

**Networking distinction:**

- `0.0.0.0:8000` is the address and port on which Uvicorn listens inside the container.
- `127.0.0.1:8000` is the address and port used to access the published service locally from the host.

For local development, use `http://127.0.0.1:8000/` when accessing the application from the host.

### 6.3 Container Lifecycle

When started interactively, the container remains running while Uvicorn serves requests.

The terminal displays application startup logs and incoming HTTP requests.

Stop the container using:

```text
Ctrl+C
```

Uvicorn should perform a graceful shutdown.

Because the container was started using `--rm`, Docker automatically removes the container after it exits.

The Docker image remains available for subsequent runs.

List available images:

```bash
docker images portfolio-api
```

### 6.4 Configure the Runtime Environment

The application reads `PORTFOLIO_ENV` when it starts.

Supported values are:

- `development`
- `test`
- `production`

If no value is supplied, the default is `development`.

Docker supports passing environment variables through the `-e` option.

To start the API in the test environment:

```bash
docker run --rm --name portfolio-api-test -p 127.0.0.1:8000:8000 -e PORTFOLIO_ENV=test portfolio-api:port13
```

Expected application startup message:

```text
Starting application in test environment.
```

Changing the environment variable does not require rebuilding the Docker image.

The same image can be configured for different supported environments at container startup.

An unsupported value prevents successful application startup.

For example:

```bash
docker run --rm -e PORTFOLIO_ENV=invalid portfolio-api:port13
```

Expected error:

```text
ValueError: Invalid PORTFOLIO_ENV: invalid. Expected development, test, or production.
```

Uvicorn reports that application startup failed, and the container exits with a nonzero status.

**Security note:** Do not embed credentials, API keys, passwords, or other secrets directly in the Dockerfile or image. Use appropriate runtime secret-management mechanisms when such configuration is introduced.

### 6.5 Verify Non-Root Execution

The runtime Docker image creates a dedicated Linux user named `appuser` with UID `10001`.

The Dockerfile uses the `USER` instruction to configure the container to run as that user by default.

Verify the user ID:

```bash
docker run --rm portfolio-api:port13 id -u
```

Expected output:

```text
10001
```

UID `0` represents the root user.

Running the application using UID `10001` avoids requiring root privileges for normal application execution.

### 6.6 Runtime Dependency Management

The Dockerfile installs dependencies in the build stage using:

```bash
uv sync --locked --no-dev --no-install-project
```

The options provide the following behavior:

| Option | Purpose |
|---|---|
| `--locked` | Uses the existing lockfile and fails if updating it would be necessary |
| `--no-dev` | Excludes the development dependency group |
| `--no-install-project` | Skips installing the application project as a Python package |

The resulting virtual environment is copied into the runtime stage.

The application source is copied separately into `/app/app`.

The runtime image contains dependencies needed to execute the API.

Development dependencies such as `pytest` and `httpx` are excluded from the current runtime image.

The application continues to use FastAPI and Uvicorn normally.

Development dependency exclusion was verified by inspecting installed Python package metadata inside the container.

Automated tests should be executed using the local development environment as described in Section 7.

### 6.7 Inspect the Docker Image

Display the image:

```bash
docker images portfolio-api
```

Inspect the image's reported size in bytes:

```bash
docker image inspect --format '{{.Size}}' portfolio-api:port13
```

This retrieves the `Size` property from Docker's image metadata.

The reported size may differ from other disk-usage measurements provided by Docker because those commands can account for image data differently.

### 6.8 Docker Troubleshooting

**Docker Engine is unavailable**

Confirm Docker Desktop or Docker Engine is running:

```bash
docker info
```

**Port 8000 is already in use**

Stop the process using the port or choose another available host port.

For example:

```bash
docker run --rm -p 127.0.0.1:8001:8000 portfolio-api:port13
```

The API will then be accessible at:

http://127.0.0.1:8001/

**Container name is already in use**

Stop and remove the existing container, or choose another container name.

**The application fails during startup**

Inspect the container output and verify that `PORTFOLIO_ENV` contains a supported value.

**The browser cannot connect to the API**

Verify:

- Docker Engine is running.
- The container has started successfully.
- Container port `8000` is published to the intended host port.
- The correct host URL is being used.
- Another application is not occupying the selected host port.

**Development dependencies are missing**

This is expected for the runtime image.

Use the local development environment to execute the project's automated tests.

### 6.9 Containerization Scope

The current Docker implementation covers the standalone `portfolio-api` service.

It does not yet provide:

- Multi-service Docker Compose orchestration.
- PostgreSQL database integration.
- Cross-service networking with the frontend or worker.
- Production deployment configuration.
- Automated container image publishing.
- Complete production security and operational hardening.

These responsibilities are planned under subsequent Portfolio Platform work items.

## 7. Run Automated Tests

Run all tests:

```bash
uv run pytest -v
```

For concise output:

```bash
uv run pytest -q
```

The existing test suite covers:

- Default environment configuration.
- Normalization of supported values.
- Rejection of invalid and empty environment values.
- Root endpoint behavior.
- Successful startup with valid configuration.
- Startup failure with invalid configuration.

**Latest verified result (macOS, 14 December 2026):** 10 tests passed, 1 warning.

The warning was:

```text
StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.
```

This is currently non-blocking because the existing test suite passes successfully.

Dependency-maintenance changes will be reviewed separately rather than introducing unrelated changes into the containerization work.

## 8. Troubleshooting

### `git`, `uv`, or Python is not found

Verify that the required tools are installed and available in your terminal's PATH.

Use the official installation instructions in Section 2.

### Dependency synchronization fails

Verify:

- The current directory is the repository root.
- `pyproject.toml` and `uv.lock` are present.
- A compatible Python version is available.
- The reported dependency resolution or installation error.

Do not regenerate the lockfile unnecessarily to resolve an unrelated local setup issue.

### Port 8000 is already in use

Stop the existing application or use another port:

```bash
uv run uvicorn app.main:app --host 127.0.0.1 --port 8001
```

For Docker-specific port conflicts, see Section 6.8.

### Invalid `PORTFOLIO_ENV`

If application startup fails with `Invalid PORTFOLIO_ENV`, verify that the variable contains one of:

- `development`
- `test`
- `production`

The value must not be empty.

### Changes to `.env` have no effect

The application does not currently load `.env` automatically.

Set `PORTFOLIO_ENV` in the process environment as described in Section 4 or Section 6.4.

### Tests report a dependency warning

A warning is not necessarily a test failure. Review the warning separately from the pytest pass/fail result.

## 9. Repository Responsibilities

The Portfolio Platform separates application responsibilities across repositories.

| Repository | Responsibility |
|---|---|
| `portfolio-api` | Backend HTTP APIs and application logic |
| `portfolio-web` | Frontend application |
| `portfolio-worker` | Background-processing component |
| `portfolio-platform` | Cross-repository local orchestration and integration setup |

The orchestration repository does not own shared application or domain logic.

## 10. Development and Roadmap

Development follows an incremental, requirement-driven approach.

Future work includes database integration, authentication, business APIs, cross-service orchestration, automated CI/security checks, and deployment.

Technical decisions, implementation scope, testing evidence, and delivery progress are tracked through Jira, GitHub pull requests, and the Portfolio Platform's Confluence documentation.

This README documents only the currently supported application setup and behavior.

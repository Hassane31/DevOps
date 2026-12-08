# DevOps Mini-Project — Contact Directory

Web contact-management app (Flask + CSV), industrialized with Docker and a
GitHub Actions CI/CD pipeline (Build → Test → Deploy).

## Team

- Name Surname — role (e.g. Docker, CI/CD, report...)
- Name Surname — role
- Name Surname — role

## Repository

Repo link: `https://github.com/<your-account>/<your-repo>`

## Project structure

```
.
├── app.py                        # Flask app (routes /, /ajouter, /supprimer)
├── contacts.csv                  # Contact storage
├── requirements.txt              # Python dependencies
├── test_app.py                   # Pytest test suite
├── Dockerfile                    # Docker image for the app
├── .dockerignore
└── .github/workflows/ci-cd.yml   # CI/CD pipeline (Build, Test, Deploy)
```

## Containerization (Docker)

The image is built from `python:3.12-slim`. Dependencies are installed in a
separate layer from the source code to take advantage of Docker's build
cache. The container exposes port **5000**.

Build and run locally:

```bash
docker build -t annuaire-contacts .

docker run -d --name annuaire-contacts \
  -p 5000:5000 \
  -v $(pwd)/contacts.csv:/app/contacts.csv \
  annuaire-contacts
```

The host's `contacts.csv` file is bind-mounted directly into the container
(`-v $(pwd)/contacts.csv:/app/contacts.csv`), so contacts added or deleted
are preserved even after the container is stopped, removed, and restarted.

Checking persistence:

```bash
# Add a contact via http://localhost:5000, then:
docker rm -f annuaire-contacts
docker run -d --name annuaire-contacts -p 5000:5000 \
  -v $(pwd)/contacts.csv:/app/contacts.csv annuaire-contacts
# The previously added contact is still there.
```

## CI/CD Pipeline (GitHub Actions)

The pipeline (`.github/workflows/ci-cd.yml`) triggers on every `push` to the
`main` branch and has 3 sequential jobs:

1. **build**: builds the Docker image and publishes it to the **GitHub
   Container Registry (GHCR)**, tagged `latest` and with the commit SHA.
2. **test** (`needs: build`): installs dependencies and runs `pytest -v`.
3. **deploy** (`needs: test`): pulls the image from GHCR, starts the
   container with the volume for `contacts.csv`, then automatically checks
   (via `curl`) that the app responds correctly on port 5000.

No extra secrets are needed: authentication to GHCR uses the `GITHUB_TOKEN`
automatically provided by GitHub Actions.

> By default, GHCR packages created by a workflow are **private**. To make
> the image publicly visible: Repo → **Packages** tab → the image package →
> **Package settings** → **Change visibility** → *Public* (or leave it
> private if the repo itself is private).

## Screenshots

_(insert here: the 3 pipeline steps shown green in the "Actions" tab, and
the published image in the "Packages" tab)_

## Difficulties encountered and solutions

- **Invalid GHCR image name**: GHCR requires image names to be fully
  lowercase, while `github.repository` can contain uppercase characters
  (e.g. from the username). → Solution: automatic lowercase conversion in
  the workflow using `tr '[:upper:]' '[:lower:]'`.
- **CSV persistence**: a recreated container was losing previous changes.
  → Solution: bind-mount the host's `contacts.csv` file as a Docker volume,
  both locally and in the pipeline's `deploy` job.
- _(add your own difficulties here: token permissions, job ordering,
  registry configuration, etc.)_

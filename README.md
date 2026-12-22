# Gopher Gains launcher

Gopher Gains is a strength training log: routines, workout sessions and every
set (weight, reps, RIR or RPE). It runs on the web, as a desktop app and on
Android, works without internet and works without an account.

This repository runs the whole stack with Docker Compose. The two projects
live in their own repositories and are included here as git submodules:

| Folder | What |
|---|---|
| [`gopher-gains/`](https://github.com/JuD4Mo/gopher-gains) | API: Go, chi, pgx, PostgreSQL, tern migrations |
| [`gopher-gains-front/`](https://github.com/JuD4Mo/gopher-gains-front) | App: Angular, Dexie (offline), Keycloak login, Tauri (desktop and Android) |
| `docker/` | API settings for Compose, Keycloak realm import and login theme |
| `scripts/` | `restore-db.sh`: load the databases from dumps |

Each project has its own README with the details.

## Get it

```bash
git clone --recurse-submodules https://github.com/JuD4Mo/gopher-gains-launcher.git
cd gopher-gains-launcher
```

Already cloned without the submodules: `git submodule update --init`.

You need Docker with Compose. Nothing else: Go, Node and Postgres run in containers.

## Run it

```bash
docker compose up -d
```

| | |
|---|---|
| App | http://localhost:4200 |
| API | http://localhost:8080/api/v1 |
| Keycloak | http://localhost:8081 (console `admin` / `admin`) |
| Mail catcher | http://localhost:8025 |

The first start downloads images and installs dependencies, so it takes a few
minutes. The code is mounted from disk: saving a Go or `.sql` file rebuilds and
restarts the API, and the app reloads by itself.

Test accounts, both with password `gopher-dev-1`:

- `admin@gophergains.test`: admin
- `member@gophergains.test`: member

Or skip the account: the app works in guest mode, keeping everything on the device.

### Data

The API runs its migrations on start. A new database has no exercises: the
catalog is data, not a migration. To start from a dump of both databases (app
and Keycloak):

```bash
scripts/restore-db.sh                  # ./gopher-gains-db.sql.gz and ./keycloak-db.sql.gz
scripts/restore-db.sh --force          # replace databases that have data (backed up to backups/ first)
```

Dumps and backups are not committed.

### Useful commands

`make` lists shortcuts for the common ones: `make up`, `make test`, `make apk`,
`make apk-install`, `make versions` and more. Without make:

```bash
docker compose logs -f backend                                   # API logs
docker compose exec backend sh -c 'go vet ./... && go test ./...'
docker compose exec frontend npx ng test --watch=false
docker compose exec frontend npx ng build --output-path /tmp/o
docker compose exec database psql -U postgres -d gopher-gains-db
docker compose down                                              # stop; data stays in volumes
```

## Builds

- **Android APK:** `make apk` (or `sh gopher-gains-front/tools/build-apk.sh`). It builds in
  Docker and writes `gopher-gains-front/dist/gopher-gains.apk`. Install it over
  the one on the phone to update without losing data: it must be signed with
  the same key and have a version that is not lower.
- **Desktop installers:** pushing a `v*` tag to `gopher-gains-front` builds
  Windows, macOS and Linux installers in GitHub Actions and publishes them as a release.

There is no deployed server yet: release builds talk to `localhost`, so away
from a machine running this stack they work in guest mode only.

## Versions

Each repository has its own version and tags (`vMAJOR.MINOR.PATCH`). The front
keeps its version in `package.json`, `src-tauri/tauri.conf.json` and
`src-tauri/Cargo.toml`; the Android version code comes from it, so raise it
before building an APK to install. A launcher tag records which commit of each
project goes together.

To release:

1. In the project: raise the version, commit, `git tag -a vX.Y.Z -m "vX.Y.Z"`,
   `git push origin main vX.Y.Z`.
2. Here: `git add <submodule> && git commit -m "chore: update submodules"`, then
   tag and push the launcher the same way.

## Update the projects

```bash
git pull --recurse-submodules              # launcher and the commits it points to
git submodule update --remote              # move each project to its latest main
```

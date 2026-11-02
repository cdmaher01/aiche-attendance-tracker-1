# AIChE Attendance

AIChE Attendance is a web application for browsing chapter events and reviewing member attendance. Registered members sign in with Google to view events and their own attendance history. Members with the `President` or `Admin` role can also manage event listings, review the roster and attendance summaries, and manage administrator access.

## Table of Contents

- [Features](#features)
- [User Guides](#user-guides)
- [Requirements](#requirements)
- [Configuration](#configuration)
- [Installation and Setup](#installation-and-setup)
- [Running the Application](#running-the-application)
- [Seed Data and Database Changes](#seed-data-and-database-changes)
- [Tests and Code Checks](#tests-and-code-checks)
- [Deployment](#deployment)
- [Support](#support)

## Features

- **Google sign-in** for accounts already registered with the application; there is no public sign-up.
- **Member event browsing** with event details, sorting, filtering, and pagination.
- **Personal attendance history** with event date/time filters.
- **Administrator dashboard** for authorized `President` and `Admin` accounts.
- **Event management** to create, edit, and delete event listings.
- **Member roster** with search, filters, sorting, and individual attendance history.
- **Admin privilege management** to grant or revoke the `Admin` role.
- **Event summaries** with school-year totals, per-event attendance, and grouped breakdowns.

The current interface does not provide member or officer creation/profile editing, or a workflow for recording or correcting attendance check-ins. Consult the user guides for detailed workflows and current limitations.

## User Guides

- [Member User Guide](./AIChE_Attendance_User_Guide.md)
- [Administrator Guide](./AIChE_Attendance_Admin_Guide.md)

## Requirements

| Component | Version / purpose |
|---|---|
| Docker Desktop with Docker Compose | Runs the development application and PostgreSQL |
| Ruby | 3.4.6 (used in the application containers) |
| Rails | 8.1.3 or compatible `~> 8.1.3` release |
| PostgreSQL | 16 in the local Compose stack |
| Google Cloud OAuth client | Required for Google sign-in |

The application uses PostgreSQL, Rails, and import maps; the development workflow does not require installing Ruby or PostgreSQL directly on the host. Ruby gems and their versions are declared in [`Gemfile`](./Gemfile) and [`Gemfile.lock`](./Gemfile.lock).

## Configuration

Create a `.env` file in the repository root with Google OAuth credentials and the attendance API key:

```dotenv
GOOGLE_CLIENT_ID=your-google-oauth-client-id
GOOGLE_CLIENT_SECRET=your-google-oauth-client-secret
ATTENDANCE_API_KEY=your-attendance-form-key
```

Create OAuth 2.0 credentials in the [Google Cloud Console](https://console.cloud.google.com/apis/credentials) and configure the authorized callback URL for the environment where the application runs. The local callback is:

```text
http://localhost:3000/auth/google_oauth2/callback
```

The local Compose configuration reads `.env` for the web service. `.env` files are ignored by Git; do not commit credentials or put real secrets in this README. Database connection settings for the local Compose services are defined in [`compose.yaml`](./compose.yaml).

## Installation and Setup

1. Clone the repository and change into its directory:

   ```bash
   git clone https://github.com/FA26-CSCE431-software-engineering/AICHE-502.git
   cd AICHE-502
   ```

2. Create the `.env` file as described in [Configuration](#configuration).

3. Build and start the application and database:

   ```bash
   docker compose up --build
   ```

   On startup, the web service installs Ruby dependencies and runs `rails db:prepare`, which creates and migrates the development database as needed.

## Running the Application

Open [http://localhost:3000](http://localhost:3000). Sign in with a Google account that has already been registered in the application. Stop the services with `Ctrl+C`; to stop and remove the containers while keeping the database volume, run:

```bash
docker compose down
```

Start the already-built stack later with:

```bash
docker compose up
```

To open a shell in the web container:

```bash
docker compose exec web bash
```

## Seed Data and Database Changes

Load the shared mock members, events, officer assignments, and attendance records:

```bash
docker compose exec web bundle exec rails db:seed
```

The seed operation is idempotent. It supplies sample records for local development; it does not create Google accounts or enable public registration.

After pulling changes that add migrations, update the development database:

```bash
docker compose exec web bundle exec rails db:migrate
```

Do not edit `db/schema.rb` manually. Create a migration under `db/migrate`, run it, and include both the migration and generated schema changes in your commit.

## Tests and Code Checks

Prepare the separate test database and run the RSpec suite:

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rails db:prepare
docker compose exec -e RAILS_ENV=test web bundle exec rspec
```

Run a focused test file, for example:

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rspec spec/models/core_models_spec.rb
```

The GitHub Actions workflow runs RSpec, Brakeman, and RuboCop on pushes and pull requests.

## Deployment

The repository includes a production [`Dockerfile`](./Dockerfile) and a Kamal configuration at [`config/deploy.yml`](./config/deploy.yml), but the Kamal file still contains example image, registry, server, and host values. Configure those values and provide production secrets and a production database before deploying; the development Compose database settings are not suitable for production.

## Support

- For account registration, role, or attendance-record questions, contact an AIChE chapter officer or the person responsible for application setup.
- For development issues, use the repository's [GitHub issue tracker](https://github.com/FA26-CSCE431-software-engineering/AICHE-502/issues).

When reporting a problem, include the page, action, and error message. Do not include passwords, Google verification codes, or unnecessary member information.

## Contact

| Name | Role | Email |
|---|---|---|
| `Omar Jafry` | `Developer` | `omar.jafry@tamu.edu` |
| `Nisha Murali` | `Developer` | `nisha_murali@tamu.edu` |
| `Jackson Bose` | `Developer` | `jascksonbose@tamu.edu` |

Customer / client contact: `Charles Maher / cdmaher@tamu.edu`

Issues and bug reports: https://github.com/FA26-CSCE431-software-engineering/AICHE-502/issues

## Credits and Acknowledgements

- **Development team:** `Omar Jafry, Nisha Murali, and Jackson Bose`
- **Client:** Texas A&M American Institute of Chemical Engineers (AIChE)
- **Docker image:** `dmartinez05/ruby_rails_postgresql`

### AI Use

- This README was revised with the assistance of Claude (Anthropic) to improve structure and completeness; all content was reviewed by the team.
- Claude and Copilot were used for assistance with coding and debugging.

# AICHE-502

## Development Setup

This project runs with Docker Compose. Install and start Docker Desktop before continuing; a local Ruby or PostgreSQL installation is not required.

Clone the repository, then build and start the development stack:

```bash
docker compose up --build
```

After the initial build, start it with:

```bash
docker compose up
```

The Rails application is available at `http://localhost:3000`. The `web` service runs Rails and the `db` service runs PostgreSQL. Starting `web` runs `db:prepare`, which creates and migrates the development database as needed.

Stop the stack with `Ctrl+C`, or remove the containers while retaining database data with:

```bash
docker compose down
```

## Seed Data

Load the shared mock members, events, officer assignments, and attendances:

```bash
docker compose exec web bundle exec rails db:seed
```

The seed file is idempotent, so rerunning the command does not create duplicate records.

## Database Changes

After pulling a branch with new migrations, update the development database:

```bash
docker compose exec web bundle exec rails db:migrate
```

Prepare the separate test database before running tests:

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rails db:prepare
```

Do not edit `db/schema.rb` manually. Create migrations in `db/migrate`, run them, and commit both the migration and the generated schema file.

## Tests

Run the full test suite against the isolated test database:

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rspec
```

Run only the core model tests:

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rspec spec/models/core_models_spec.rb
```

## Working Inside the Container

To open a shell in the Rails container:

```bash
docker compose exec web bash
```

Then use standard Rails commands without a `docker compose exec` prefix:

```bash
bundle exec rails console
bundle exec rails db:migrate
RAILS_ENV=test bundle exec rspec
```
# Customer Administrator Training

This outline prepares the AIChE chapter President and designated administrators to own the AIChE Attendance application, its GitHub repository, and its production deployment. Complete the sessions with a developer who can transfer the required accounts and access.

## Training Goals

By the end of training, the customer administrators should be able to:

- Manage the application as a President or Admin.
- Safely manage repository access, review changes, and coordinate releases.
- Configure and operate the Heroku application and its production database.
- Respond to service incidents, restore service, and escalate issues appropriately.

## Required Attendees and Access

| Role | Training responsibility | Required access |
|---|---|---|
| Chapter President | Owns production access and approves releases and recoveries | GitHub repository admin, Heroku app owner, Google Cloud OAuth owner |
| Designated Admin | Performs routine application administration and assists with releases | Application Admin role, GitHub collaborator, Heroku access appropriate to duties |
| Technical contact | Supports deployment, database, and incident work | GitHub write access and Heroku access as approved by the President |

Before handoff, confirm that at least two chapter-controlled accounts have administrative access to GitHub, Heroku, and the Google Cloud project. Do not rely on a former student, developer, or a single individual to retain sole access.

## Part 1: Application Administration

1. Sign in with an already registered Google account.
2. Locate the administrator dashboard and the in-app administrator guide at `/help/admin`.
3. Practice the following in a non-production environment or with approved test data:
   - Creating, editing, and deleting an event.
   - Searching the roster and reviewing a member's attendance history.
   - Viewing event summaries and year-end reports.
   - Granting, revoking, and transferring administrator privileges.
4. Review the current limitations: the application does not provide public sign-up, member profile editing, or a user interface for correcting attendance check-ins.
5. Establish the chapter's process for approving admin access and preserving attendance records.

## Part 2: Repository Ownership and Change Management

1. Transfer or confirm chapter ownership of the GitHub repository and add the President plus a backup administrator as repository administrators.
2. Review [README.md](./README.md), especially configuration, local setup, tests, deployment, and recovery guidance.
3. Review the GitHub Actions results for every proposed change. The project runs RSpec, Brakeman, and RuboCop on pushes and pull requests.
4. Use a pull request for all changes. The President or designated reviewer should approve the change after checks pass before merging.
5. Protect the default branch so direct pushes are limited and pull-request review is required, if the chapter's GitHub plan supports branch protection.
6. Store operational credentials only in the appropriate platform secret store. Never commit `.env` files, API keys, OAuth client secrets, database URLs, or Heroku tokens.

## Part 3: Local Setup for Review and Testing

1. Install Docker Desktop and Docker Compose.
2. Create a local `.env` file containing the values documented in [README.md](./README.md):

   ```dotenv
   GOOGLE_CLIENT_ID=your-google-oauth-client-id
   GOOGLE_CLIENT_SECRET=your-google-oauth-client-secret
   ATTENDANCE_API_KEY=your-attendance-form-key
   ```

3. Configure the Google Cloud OAuth callback URL for the local environment:

   ```text
   http://localhost:3000/auth/google_oauth2/callback
   ```

4. Start the local stack:

   ```bash
   docker compose up --build
   ```

5. Verify the application at `http://localhost:3000`, then run the test suite before approving a release:

   ```bash
   docker compose exec -e RAILS_ENV=test web bundle exec rails db:prepare
   docker compose exec -e RAILS_ENV=test web bundle exec rspec
   ```

## Part 4: Heroku Deployment Operations

The President already owns the Heroku application. The repository includes [app.json](./app.json) for Heroku and [Procfile](./Procfile), which runs database migrations during Heroku releases.

1. Confirm that the President and backup administrator retain access to both the staging and production Heroku apps, using chapter-controlled accounts and billing information.
2. Confirm that each app uses the `heroku-24` stack, the Ruby and Node.js buildpacks, and an appropriate Heroku Postgres plan. Do not use a development-only database plan for production attendance data.
3. Configure and review the config vars for each environment. At minimum, configure `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, and `ATTENDANCE_API_KEY`; also configure any Rails credentials or database settings required by the deployed app. Set values through the Heroku dashboard or CLI, never in the repository.
4. Configure the Google Cloud OAuth callback URL for the production app:

   ```text
   https://<heroku-app-name>.herokuapp.com/auth/google_oauth2/callback
   ```

5. Follow the established deployment pipeline:
   - Pull requests targeting `test` automatically update the staging app.
   - Pull requests targeting `main` automatically update the production app.
   - Review the staging app before opening or approving a pull request to `main`.
6. Confirm that the release command in [Procfile](./Procfile) completes successfully after each automatic deployment.
7. After every deployment, verify the app for the environment updated:
   - `https://<heroku-app-name>.herokuapp.com/up` returns a healthy response.
   - Google sign-in completes successfully.
   - An authorized administrator can view the dashboard.
   - The Heroku release and application logs show no unexpected errors.
8. Record the Heroku app name, release version, deployment time, pull request, deployer, and validation result in the chapter's operational record.

## Part 5: Backup, Recovery, and Rollback

1. Configure scheduled production database backups and confirm who receives backup-failure notifications.
2. Before a release that includes a migration, confirm a recent backup is available and record the current Heroku release version.
3. For an application-only incident, identify whether staging or production is affected, then use that app's Heroku Dashboard **Activity** page or the Heroku CLI to roll back to the last known-good release. Verify `/up`, Google sign-in, and administrator access after the rollback.
4. Do not assume an application rollback reverses a database migration. For schema incompatibility, corruption, or data loss:
   - Stop further releases and preserve relevant logs.
   - Contact the President and technical contact.
   - Restore the production database from the approved pre-release backup using Heroku Postgres recovery procedures.
   - Deploy the application release that is compatible with the restored database.
   - Validate application health and critical administrator workflows before reopening normal use.
5. Document the incident, release version, backup or restore time, actions taken, validation results, and follow-up work.

## Handoff Checklist

- [ ] President and backup administrator have chapter-controlled GitHub, Heroku, and Google Cloud access.
- [ ] The `test` branch deploys to staging and the `main` branch deploys to production.
- [ ] Production OAuth callback URL and Heroku config vars are configured and tested.
- [ ] Heroku Postgres backups are enabled, and a restore procedure has been reviewed.
- [ ] Current production app name, release version, and support contacts are recorded outside the repository.
- [ ] The customer has completed a supervised application update and rollback exercise.
- [ ] The customer knows how to use the GitHub issue tracker for development issues and how to escalate a production outage.

## Escalation

For account registration, role, or attendance record questions, contact the responsible AIChE chapter officer. For defects or requested code changes, open an issue in the repository's GitHub issue tracker with the page, action, error message, and deployment/release information. Do not include passwords, OAuth codes, API keys, or unnecessary member information in an issue.

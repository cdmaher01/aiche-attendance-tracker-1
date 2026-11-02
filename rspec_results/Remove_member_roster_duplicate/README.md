# Remove duplicate "Member roster" button: test results

Branch: `Remove_member_roster_duplicate`

| Run | File | Result |
|---|---|---|
| New tests (T-DUP-1 to T-DUP-15) | `remove_member_roster_duplicate_results.json` | 15 examples, 0 failures (10 sunny, 5 rainy) |
| Full suite, after change | `full_suite_results.json` | 355 examples, 0 failures, 11 pre-existing pending |
| Full suite, before change | `baseline_before_change_results.json` | 341 examples, 0 failures, 11 pre-existing pending |

Coverage: 477/479 lines (99.58%), the same before and after. The two uncovered lines are in existing code (`attendances_controller.rb:33`, `admin/events_controller.rb:11`); they're covered on the US-14/US-21 branch.

## Changes
- `app/views/admin/dashboards/show.html.erb`: removed the "Member roster" button. "Manage members" (same `/admin/roster` page) remains, and its tooltip now also mentions search, filter, sort, and attendance.
- `spec/requests/us13_admin_roster_spec.rb`: removed T-US13-1, the only test that used the "Member roster" button (it checked the dashboard link's text).
- `spec/requests/remove_member_roster_duplicate_spec.rb` (new): 15 tests: the button is gone, Manage members is the only roster link, other buttons are unchanged, roster search/add/edit/delete/attendance still work, the Help guide points to Manage members, and access control is unchanged.
- `docs/admin_guide.md` (shown by the Help button): replaced "Member roster" button references with "Manage members".
- `Gemfile`: added `gem "redcarpet", "~> 3.6"`. It was already in `Gemfile.lock` (Help page commit `be09d51`) but missing from the Gemfile, which makes `bundle install` drop it and breaks loading the test suite.

Tests run on Ruby 3.3.6 + PostgreSQL 16 in Claude's sandbox (gems built from GitHub); rerun in Docker to confirm on the project's setup.

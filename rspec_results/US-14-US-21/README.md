# US-14 & US-21 test results

Branch: `us-14-21-event-summary` · Run on 408-example full suite · **0 failures · 100.0% SimpleCov line coverage (549/549)**

| Run | File | Result |
|---|---|---|
| US-14 tests only (`-e T-US14`) | `us14_test_results.json` | 33 examples, 0 failures |
| US-21 tests only (`-e T-US21`) | `us21_test_results.json` | 50 examples, 0 failures |
| Unit (model) specs | `unit_test_results.json` | 19 examples, 0 failures |
| Integration (request) specs | `integration_test_results.json` | 66 examples, 0 failures |
| Full suite, after code | `full_suite_results.json` | 408 examples, 0 failures, 11 pending |
| Full suite, before code (baseline) | `baseline_before_code_results.json` | 323 examples, 0 failures, 11 pending |
| Coverage (total + per file) | `coverage_summary.json` | 100.0% after (99.55% before) |
| Sample CSV export (demo data) | `sample_export_2026-27.csv` | — |

The 11 pending examples are the pre-existing generated placeholder specs ("add some examples to (or delete) …"); none are from US-14/US-21.

## Work done

### US-14 — Attendance by classification chart (AC-14.1)
- **`app/models/event_summary.rb`**: added `CORE_CLASSIFICATIONS`, `UNCLASSIFIED` ("Not listed"), `ClassificationCount`, `EventSummary.classification_of`, `EventSummary.classification_breakdown`, `#by_classification`, `Row#check_ins`, `Row#by_classification`, and `EventSummary.choose_year` (shared year picker, now also used by the US-15 controller).
- **`app/views/admin/event_summaries/_classification_chart.html.erb`** (new): horizontal bar chart (count + share per bar, hover text with check-ins/members/share) plus an accessible table view of the same numbers.
- **`app/views/admin/event_summaries/show.html.erb`**: renders the chart for the chosen school year; each event's drill-down now lists that event's attendance by classification; adds a "Year-end report" button.
- **`app/assets/stylesheets/application.css`**: `.class-chart*` and `.report-actions` styles.
- Rules: every check-in counts (members and officers), grouped by the member's classification on file (case-insensitive). Freshman–Senior always show; Graduate and "Not listed" (blank/unknown) show only when someone in them attended, so bars always sum to total attendance.

### US-21 — Year-end report + CSV export (AC-21.1 – 21.5)
- **`app/models/year_end_report.rb`** (new): wraps the same `EventSummary` the Total Event Summary uses (so totals always match, AC-21.5); summary metrics incl. officer-led events; report period / final vs year-to-date; filename; RFC 4180 CSV writer with UTF-8 BOM and formula-injection guard (no `csv` gem dependency, since Ruby 3.4 no longer ships it by default).
- **`app/controllers/admin/year_end_reports_controller.rb`** (new): `GET /admin/year_end_report` (HTML) and `GET /admin/year_end_report.csv` (download); other formats return 406; admins only via `Admin::BaseController`.
- **`app/views/admin/year_end_reports/show.html.erb`** (new): summary tiles, officer events table, classification graph (shared partial), attendance-per-event table with classification columns, year picker, Download CSV button.
- **`config/routes.rb`**: `resource :year_end_report, only: :show`. **`app/views/admin/dashboards/show.html.erb`**: "Year-end report" button.
- CSV sections: header (school year, period, status, generated) → Summary → Officer events → Attendance by classification (with a text "graph" column) → Attendance per event (per-classification columns + totals row).

### Supporting specs
- `spec/requests/us14_classification_chart_spec.rb`, `spec/requests/us21_year_end_report_spec.rb`, `spec/models/us14_us21_reports_spec.rb`, `spec/support/report_csv_helpers.rb` (small RFC 4180 reader for the specs).
- `spec/requests/coverage_gaps_us14_us21_spec.rb`: **not US-14/US-21 work** — closes the two lines that were already uncovered before this branch (admin New-event page; Add-Attendee error path) to reach 100%.

## US-14 tests — 33 total (17 sunny, 16 rainy)
| ID | Type | AC | Test | Location | Result |
|---|---|---|---|---|---|
| T-US14-1 | sunny | AC-14.1 | The event summary shows an "Attendance by classification" chart | `spec/requests/us14_classification_chart_spec.rb:113` | passed |
| T-US14-2 | sunny | AC-14.1 | The chart has one bar per classification, Freshman through Senior in school-year order | `spec/requests/us14_classification_chart_spec.rb:122` | passed |
| T-US14-3 | sunny | AC-14.1 | Each bar shows its check-in count and share of all check-ins | `spec/requests/us14_classification_chart_spec.rb:130` | passed |
| T-US14-4 | sunny | AC-14.1 | Officer check-ins are included under the officer's classification | `spec/requests/us14_classification_chart_spec.rb:141` | passed |
| T-US14-5 | sunny | AC-14.1 | The bars add up to the page's total attendance | `spec/requests/us14_classification_chart_spec.rb:151` | passed |
| T-US14-6 | sunny | AC-14.1 | Bars are scaled to the largest classification | `spec/requests/us14_classification_chart_spec.rb:158` | passed |
| T-US14-7 | sunny | AC-14.1 | Hovering a bar names the classification, check-ins, members, and share | `spec/requests/us14_classification_chart_spec.rb:168` | passed |
| T-US14-8 | sunny | AC-14.1 | A table view lists check-ins, distinct members, and share for each classification | `spec/requests/us14_classification_chart_spec.rb:181` | passed |
| T-US14-9 | sunny | AC-14.1 | Choosing an earlier school year charts that year's attendance | `spec/requests/us14_classification_chart_spec.rb:195` | passed |
| T-US14-10 | sunny | AC-14.1 | Each event's drill-down shows that event's attendance by classification | `spec/requests/us14_classification_chart_spec.rb:204` | passed |
| T-US14-11 | sunny | AC-14.1 | A Graduate bar appears once a graduate student attends | `spec/requests/us14_classification_chart_spec.rb:217` | passed |
| T-US14-12 | sunny | AC-14.1 | The chart sits on the same page as the year's totals and bar chart | `spec/requests/us14_classification_chart_spec.rb:228` | passed |
| T-US14-13 | rainy | AC-14.1 | Graduate and "Not listed" bars are left out when no one in them attended, but Freshman–Senior always show | `spec/requests/us14_classification_chart_spec.rb:239` | passed |
| T-US14-14 | rainy | AC-14.1 | A member with no classification is counted as "Not listed" and the chart explains it | `spec/requests/us14_classification_chart_spec.rb:248` | passed |
| T-US14-15 | rainy | AC-14.1 | Older records with odd casing or an unknown classification are still grouped correctly | `spec/requests/us14_classification_chart_spec.rb:258` | passed |
| T-US14-16 | rainy | AC-14.1 | A member attending several events is counted once per check-in but once in the Members column | `spec/requests/us14_classification_chart_spec.rb:269` | passed |
| T-US14-17 | rainy | AC-14.1 | Check-ins at upcoming events are not charted | `spec/requests/us14_classification_chart_spec.rb:277` | passed |
| T-US14-18 | rainy | AC-14.1 | An event with no check-ins has no classification list in its drill-down | `spec/requests/us14_classification_chart_spec.rb:284` | passed |
| T-US14-19 | rainy | AC-14.1 | When held events have no check-ins, every bar is empty and a message says so | `spec/requests/us14_classification_chart_spec.rb:291` | passed |
| T-US14-20 | rainy | AC-14.1 | The empty-state message is not shown when there are check-ins | `spec/requests/us14_classification_chart_spec.rb:306` | passed |
| T-US14-21 | rainy | AC-14.1 | The chart is not shown when no events have been held | `spec/requests/us14_classification_chart_spec.rb:313` | passed |
| T-US14-22 | rainy | AC-14.1 | Classification comes from the member's current record, so a member who moves up a year is charted under the new classification | `spec/requests/us14_classification_chart_spec.rb:321` | passed |
| T-US14-23 | rainy | AC-14.1 | A malformed year still shows the current year's chart | `spec/requests/us14_classification_chart_spec.rb:329` | passed |
| T-US14-24 | rainy | AC-14.1 | A general member is redirected away and sees no chart | `spec/requests/us14_classification_chart_spec.rb:341` | passed |
| T-US14-25 | rainy | AC-14.1 | A guest is sent to the login page | `spec/requests/us14_classification_chart_spec.rb:349` | passed |
| T-US14-26 | sunny | unit | Returns the standard classification name | `spec/models/us14_us21_reports_spec.rb:28` | passed |
| T-US14-27 | rainy | unit | Ignores case and surrounding spaces on older records | `spec/models/us14_us21_reports_spec.rb:33` | passed |
| T-US14-28 | rainy | unit | Blank, missing, and unknown classifications are "Not listed" | `spec/models/us14_us21_reports_spec.rb:39` | passed |
| T-US14-29 | sunny | unit | Counts check-ins and distinct members per classification | `spec/models/us14_us21_reports_spec.rb:49` | passed |
| T-US14-30 | sunny | unit | all: true keeps every group, including Graduate and Not listed | `spec/models/us14_us21_reports_spec.rb:71` | passed |
| T-US14-31 | rainy | unit | With no check-ins, the four core groups are all zero | `spec/models/us14_us21_reports_spec.rb:76` | passed |
| T-US14-32 | sunny | unit | EventSummary#by_classification covers only held events of the year | `spec/models/us14_us21_reports_spec.rb:84` | passed |
| T-US14-33 | sunny | unit | A Row's breakdown covers just that event | `spec/models/us14_us21_reports_spec.rb:98` | passed |

## US-21 tests — 50 total (29 sunny, 21 rainy)
| ID | Type | AC | Test | Location | Result |
|---|---|---|---|---|---|
| T-US21-1 | sunny | AC-21.1 | The admin dashboard and the event summary link to the year-end report | `spec/requests/us21_year_end_report_spec.rb:138` | passed |
| T-US21-2 | sunny | AC-21.1 | The report page shows the year's event count, member, officer, and total attendance | `spec/requests/us21_year_end_report_spec.rb:149` | passed |
| T-US21-3 | sunny | AC-21.1 | The report lists officer events: each officer's events led and their attendance | `spec/requests/us21_year_end_report_spec.rb:159` | passed |
| T-US21-4 | sunny | AC-21.1 | The CSV Summary section has the same yearly totals | `spec/requests/us21_year_end_report_spec.rb:171` | passed |
| T-US21-5 | sunny | AC-21.1 | The CSV Officer events section lists each officer's events and attendance | `spec/requests/us21_year_end_report_spec.rb:178` | passed |
| T-US21-6 | rainy | AC-21.1 | Upcoming events are not counted, even for the officer leading them | `spec/requests/us21_year_end_report_spec.rb:192` | passed |
| T-US21-7 | rainy | AC-21.1 | A year with no events held reports zeros and says so | `spec/requests/us21_year_end_report_spec.rb:201` | passed |
| T-US21-8 | rainy | AC-21.1 | When every event has an officer, no events are counted as unassigned | `spec/requests/us21_year_end_report_spec.rb:216` | passed |
| T-US21-9 | sunny | AC-21.2 | The report page lists every held event with its attendance and classification breakdown | `spec/requests/us21_year_end_report_spec.rb:229` | passed |
| T-US21-10 | sunny | AC-21.2 | The CSV lists each held event in date order with a totals row | `spec/requests/us21_year_end_report_spec.rb:249` | passed |
| T-US21-11 | sunny | AC-21.2 | Each event name on the report page links to the event | `spec/requests/us21_year_end_report_spec.rb:270` | passed |
| T-US21-12 | rainy | AC-21.2 | A held event with no check-ins or officer is listed with zeros and "None" | `spec/requests/us21_year_end_report_spec.rb:278` | passed |
| T-US21-13 | rainy | AC-21.2 | Commas, quotes, and line breaks in event data are quoted correctly in the CSV | `spec/requests/us21_year_end_report_spec.rb:288` | passed |
| T-US21-14 | rainy | AC-21.2 | Text that looks like a spreadsheet formula is neutralized | `spec/requests/us21_year_end_report_spec.rb:301` | passed |
| T-US21-15 | rainy | AC-21.2 | HTML in an event name is escaped on the report page | `spec/requests/us21_year_end_report_spec.rb:314` | passed |
| T-US21-16 | rainy | AC-21.2 | Accented names come through intact in the UTF-8 CSV | `spec/requests/us21_year_end_report_spec.rb:322` | passed |
| T-US21-17 | sunny | AC-21.3 | The report page shows the classification bar chart | `spec/requests/us21_year_end_report_spec.rb:333` | passed |
| T-US21-18 | sunny | AC-21.3 | The CSV includes the classification graph as a table with text bars scaled to the largest group | `spec/requests/us21_year_end_report_spec.rb:347` | passed |
| T-US21-19 | sunny | AC-21.3 | An earlier year's graph shows that year's classifications | `spec/requests/us21_year_end_report_spec.rb:362` | passed |
| T-US21-20 | rainy | AC-21.3 | With events held but no check-ins, the graph is empty and shares are 0% | `spec/requests/us21_year_end_report_spec.rb:374` | passed |
| T-US21-21 | sunny | AC-21.4 | The CSV downloads as an attachment named for the school year | `spec/requests/us21_year_end_report_spec.rb:389` | passed |
| T-US21-22 | sunny | AC-21.4 | The CSV starts with a byte-order mark and a report header | `spec/requests/us21_year_end_report_spec.rb:401` | passed |
| T-US21-23 | sunny | AC-21.4 | The CSV has its five sections in order, separated by blank lines | `spec/requests/us21_year_end_report_spec.rb:415` | passed |
| T-US21-24 | sunny | AC-21.4 | The report page has a Download CSV button for the chosen year | `spec/requests/us21_year_end_report_spec.rb:429` | passed |
| T-US21-25 | sunny | AC-21.4 | A past year's CSV is marked final and covers the whole year | `spec/requests/us21_year_end_report_spec.rb:439` | passed |
| T-US21-26 | sunny | AC-21.4 | The report page says whether the year is final or year to date | `spec/requests/us21_year_end_report_spec.rb:453` | passed |
| T-US21-27 | sunny | AC-21.4 | The year dropdown lists every school year, newest first | `spec/requests/us21_year_end_report_spec.rb:464` | passed |
| T-US21-28 | rainy | AC-21.4 | An unknown, future, or malformed year falls back to the current school year | `spec/requests/us21_year_end_report_spec.rb:475` | passed |
| T-US21-29 | rainy | AC-21.4 | Formats other than HTML and CSV are refused | `spec/requests/us21_year_end_report_spec.rb:490` | passed |
| T-US21-30 | rainy | AC-21.4 | Every CSV row has the same number of columns as its section header | `spec/requests/us21_year_end_report_spec.rb:498` | passed |
| T-US21-31 | sunny | AC-21.5 | The report page totals match the event summary | `spec/requests/us21_year_end_report_spec.rb:512` | passed |
| T-US21-32 | sunny | AC-21.5 | The CSV totals match the event summary for every school year | `spec/requests/us21_year_end_report_spec.rb:519` | passed |
| T-US21-33 | sunny | AC-21.5 | The CSV's per-event attendance matches the event summary's running summary | `spec/requests/us21_year_end_report_spec.rb:529` | passed |
| T-US21-34 | sunny | AC-21.5 | The CSV classification totals match the event summary's chart | `spec/requests/us21_year_end_report_spec.rb:539` | passed |
| T-US21-35 | rainy | AC-21.5 | A new check-in changes the event summary and the report the same way | `spec/requests/us21_year_end_report_spec.rb:551` | passed |
| T-US21-36 | rainy | AC-21.5 | An event earlier today counts in both, one later today in neither | `spec/requests/us21_year_end_report_spec.rb:561` | passed |
| T-US21-37 | rainy | AC-21.4 | A general member is redirected and gets no CSV | `spec/requests/us21_year_end_report_spec.rb:580` | passed |
| T-US21-38 | rainy | AC-21.4 | An officer without admin status is redirected from the report page | `spec/requests/us21_year_end_report_spec.rb:589` | passed |
| T-US21-39 | rainy | AC-21.4 | A guest is sent to the login page for the page and the CSV | `spec/requests/us21_year_end_report_spec.rb:597` | passed |
| T-US21-40 | sunny | unit | Picks the requested year when it is offered | `spec/models/us14_us21_reports_spec.rb:112` | passed |
| T-US21-41 | rainy | unit | Falls back to the newest year for anything else | `spec/models/us14_us21_reports_spec.rb:117` | passed |
| T-US21-42 | sunny | unit | Names the CSV file after the school year | `spec/models/us14_us21_reports_spec.rb:125` | passed |
| T-US21-43 | sunny | unit | Lists the summary metrics in report order | `spec/models/us14_us21_reports_spec.rb:131` | passed |
| T-US21-44 | sunny | unit | Counts officer-led events and events with no officer | `spec/models/us14_us21_reports_spec.rb:139` | passed |
| T-US21-45 | rainy | unit | The report is year to date until Jul 31 ends, then final | `spec/models/us14_us21_reports_spec.rb:149` | passed |
| T-US21-46 | sunny | unit | YearEndReport.number shows numbers like the summary page | `spec/models/us14_us21_reports_spec.rb:159` | passed |
| T-US21-47 | sunny | unit | YearEndReport.text_bar scales to 20 marks with at least one for any attendance | `spec/models/us14_us21_reports_spec.rb:164` | passed |
| T-US21-48 | sunny | unit | YearEndReport.officer_names sorts names and says None when empty | `spec/models/us14_us21_reports_spec.rb:172` | passed |
| T-US21-49 | rainy | unit | CSV text cells are guarded against formulas and quoted when needed | `spec/models/us14_us21_reports_spec.rb:182` | passed |
| T-US21-50 | rainy | unit | An empty year still produces a complete CSV | `spec/models/us14_us21_reports_spec.rb:198` | passed |

## Coverage-gap tests (pre-existing code) — 2 total
| ID | Type | AC | Test | Location | Result |
|---|---|---|---|---|---|
| COV-1 | sunny | — | An admin can open the New event page | `spec/requests/coverage_gaps_us14_us21_spec.rb:18` | passed |
| COV-2 | rainy | — | Adding an attendee with an invalid classification shows the error and records nothing | `spec/requests/coverage_gaps_us14_us21_spec.rb:25` | passed |

## RuboCop and Brakeman
Not run in the sandbox (RuboCop's parser gem can't be built there). New Ruby files were checked by hand against `.rubocop.yml` (100-character lines, 5-space indentation, 2+ character block names). Run both in Docker; see the commands in the PR description and save the output here as `rubocop_results.txt` and `brakeman_results.txt`.

## How these were run
Ruby 3.3.6 + PostgreSQL 16 in Claude's cloud sandbox, Rails 8.1.4 with app gems built from their GitHub sources (rubygems.org was unreachable there), so a few gem patch versions differ from `Gemfile.lock`. Capybara's `regexp_parser` dependency was stubbed in the sandbox only (none of the specs use regex text matching). Nothing about the project's Gemfile or lockfile was changed. To reproduce on the project's own setup: `bundle exec rspec --format json --out rspec_results/US-14-US-21/full_suite_results.json`.

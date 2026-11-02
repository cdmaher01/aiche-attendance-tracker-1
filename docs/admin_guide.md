# AIChE Attendance: Administrator Guide

This guide describes the administrator workflows currently available in AIChE Attendance: managing event listings, reviewing the member roster and individual attendance, managing administrator access, and reviewing event attendance summaries. For member-facing browsing and attendance history, see the [AIChE Attendance Member User Guide](./AIChE_Attendance_User_Guide.md).

## Contents

1. [Getting started](#getting-started)
2. [Administrator dashboard](#administrator-dashboard)
3. [Member roster and attendance](#member-roster-and-attendance)
4. [Managing events](#managing-events)
5. [Record or remove attendance](#record-or-remove-attendance)
6. [Admin privileges](#admin-privileges)
7. [Event summary](#event-summary)
8. [Training path](#training-path)
9. [Quick reference](#quick-reference)
10. [Troubleshooting and operating boundaries](#troubleshooting-and-operating-boundaries)
11. [Terms](#terms)

## Getting started

### Access requirements

- Use the application address supplied by the chapter or system administrator. `http://localhost:3000` is for a locally running development copy.
- Sign in with the Google account whose email is registered in AIChE Attendance.
- The `President` and `Admin` roles can access the administrator area. Administrator access is separate from Google authentication: a registered account without one of those roles cannot access admin pages.

There is no public sign-up form. If your Google account is not registered, contact the person responsible for application setup. Do not share passwords or Google verification codes.

### Sign in

1. Open `/admin/login` or choose **Log in** from the home page and complete Google sign-in.
2. Select the Google account registered for your chapter role.
3. If an account without an administrator role is used at the administrator sign-in page, access is refused; use member sign-in or ask an administrator to review the account's role.
4. After successful sign-in, open **Admin dashboard** from the header.

The header also provides **Help** (this guide, with a button to switch to the member guide), **My attendance**, **Events**, and **Sign out**. Sign out before switching Google accounts on a shared device.

## Administrator dashboard

The dashboard links to the following tools:

| Tool | Address | Purpose |
|---|---|---|
| **Manage events** | `/admin/events` | Create, edit, and delete event listings |
| **Manage members** | `/admin/roster` | Open the Member Roster: search, filter, and sort members; add, edit, and delete them; open an individual attendance history |
| **Manage admin privileges** | `/admin/privileges` | Grant or revoke the `Admin` role |
| **Event summary** | `/admin/event_summary` | Review school-year event and attendance metrics |

Officer role assignment is not yet available: new members are created with the `Member` role, and only the `Admin` role can be granted through **Manage admin privileges**.

## Member roster and attendance

### Find and filter members

From the dashboard, choose **Manage members** to open the Member Roster. The roster displays each matching member's last name, first name, email, role, major, and classification. Use the controls above the table:

- **Search** matches part of a member's first name, last name, full name, or email. Search is case-insensitive.
- **Classification** filters to a classification, such as Freshman, Sophomore, Junior, Senior, or Graduate.
- **Role** filters by the account's role.
- **Major** filters by major.
- Choose **Filter** to apply the entered criteria. Multiple filters can be combined.
- Choose **Clear** to return to the unfiltered roster.
- Choose **Add New Member** to create a member (see [Add, edit, or delete a member](#add-edit-or-delete-a-member)).

The count above the table reflects the number of matching members. Optional major and classification values may appear as an em dash when absent.

### Sort the roster

Choose a column heading to sort by last name, first name, email, role, major, or classification. Choosing the active heading again reverses its direction. Sorting keeps the current search and filters. Empty values sort last; ties are ordered by last name and first name. The default order is last name ascending.

### Review an individual's attendance

Choose a member's first or last name to open their profile. It includes their name, email, role, major, classification, the number of recorded events attended, and an attendance table with:

- Event name (linked to the event details)
- Event date and time
- Role at the time of check-in
- Check-in time

Records are ordered by event date, newest first. If no attendance is recorded, the page displays an empty-state message. Use **Back to roster** to return.

Use **Occurring After** and **Occurring Before** to limit the attendance table by event date. Each selected date is inclusive. Choose **Apply** to filter or **Clear** to restore the complete attendance record.

Member identity and attendance are sensitive information. Access and share them only for authorized chapter work. The roster and profile pages are read-only for attendance; record or remove check-ins from the event's page (see [Record or remove attendance](#record-or-remove-attendance)).

### Add, edit, or delete a member

1. From the dashboard, choose **Manage members**, then choose **Add New Member**.
2. Enter first name, last name, and email (all required; the email must be unique), choose a classification, and enter the major as a short code of up to four letters, such as `CHEN`.
3. Save. The new member is created with the `Member` role and appears in the roster.
4. To change a member, choose **Edit** on their roster row, update the fields, and save.
5. To remove a member, choose **Delete** on their row and confirm. Deletion cannot be undone.

The roster's last column shows whether a member was auto-created (`true`) by an attendance check-in for an email that was not yet registered, rather than added by an administrator.

## Managing events

### View events

Open **Manage events**. The table lists each event's name, date and time, type, officer lead(s), and the available **Edit** and **Delete** actions. Choose **Add event** to create a listing. If the list is empty, the page says that no events have been posted.

### Create an event

1. Choose **Add event**.
2. Enter an **Event name** and **Date and time**; both are required.
3. Enter the **Location** and **Description** as needed.
4. Select an **Event type**; this is required.
5. Optionally select one or more **Officer leads**. Available leads are members with an Officer, President, or Admin role.
6. Save the form.
7. Confirm the event appears in **Manage events** and, where appropriate, in the member-facing event list.

If the form cannot be saved, the page displays validation errors. Correct the listed fields and resubmit.

### Edit an event

1. Find the event in **Manage events** and choose **Edit**.
2. Update the relevant fields. Keep the event name, date and time, and event type populated.
3. Save and check the confirmation message.
4. Verify the updated values in the management list or member-facing event page.

### Delete an event

1. Choose **Delete** on the event row.
2. Read the confirmation prompt, which names the event and warns that deletion cannot be undone.
3. Confirm only after verifying that the chapter intends to remove the listing. Otherwise cancel.

Deletion removes the listing from event management and the member-facing event list. The application does not provide an undo control. Confirm with the chapter before deleting a live or historical event.

## Record or remove attendance

Open an event's detail page (from **Events**) while signed in as an administrator. Only administrators see the attendance section.

1. In **Add Attendee**, enter the attendee's email address. This is the only required field.
2. If the email already belongs to a member, that member is checked in with the current time. First name, last name, classification, and major are only used when the email is new; a new member is created with the `Member` role and flagged as auto-created. Provide first and last name for new members.
3. Choose **Add Attendee**. A confirmation message appears. If the member is already recorded for the event, you are told so and nothing is duplicated.
4. To remove a record, choose **Remove** beside the attendee and confirm.

Check-ins can also be sent by an external check-in tool through the attendance API (`POST /api/attendance`), which requires an `X-Api-Key` header matching the server's `ATTENDANCE_API_KEY`. Contact the person responsible for application setup for details.

## Admin privileges

Open **Manage admin privileges** to see member names, emails, current roles, and available actions.

- **Grant admin** assigns the `Admin` role to a member.
- **Revoke admin** changes another administrator's role to `Member`.
- A user cannot revoke their own administrator status; the current account is shown as **You** instead of an action.
- Confirmation prompts appear before granting or revoking access. Verify the person and action before confirming.

Grant access only to people authorized to administer the application. Revoking admin access does not delete the account; it changes the role to `Member`. If an outgoing officer's role should be something other than `Member`, the application does not expose a role-edit workflow on this page. Coordinate role changes with the chapter's established setup process.

This tool manages administrator access only. Use the roster to add, edit, or delete member accounts.

## Event summary

Open **Event summary** to review attendance for a selected school year. School years run **August 1 through July 31** and are labeled by the starting year (for example, `2026–27`). Use the **School year** menu and choose **Show** to change years. Available years are listed newest first. The current selection falls back to the current school year if the requested year is unavailable.

Only events whose scheduled date and time have passed are included. Upcoming events are excluded until they happen. If no events have been held in the selected year, the page displays that no-events message.

### Year-to-date totals

The summary reports:

- **Events held** — events that have taken place in the selected school year.
- **Member attendance** — check-ins whose role at check-in was `Member`.
- **Officer attendance** — check-ins whose role at check-in was anything other than `Member`.
- **Total attendance** — member plus officer check-ins.
- **Average per event** — total check-ins divided by events held, to one decimal place; zero when no event has been held.

These are check-in counts, not unique-person counts. A person attending multiple events contributes multiple attendance records.

### Attendance by event and running summary

The attendance chart shows each event's member and officer check-in counts. Bar lengths are relative to the busiest event. Expand an event row to see the names of the members and officers checked in; officer entries also show their role at check-in.

The running summary table lists each event's date, name, event series/type, member/officer/total counts, and cumulative counts through that event. Events appear in chronological order.

### Grouped breakdowns

- **By officer in charge** groups events under their assigned officer lead. An event with multiple officer leads appears under each one, so these group totals may add up to more than the overall year total. Events without an assigned officer are grouped under **No officer assigned**.
- **By event series** groups events by event type, such as General Meeting.

Attendance names and totals are sensitive chapter information. Share summary details and attendee lists only with authorized recipients.

## Training path

Use a practice environment and trainer-provided account/data. Do not create, modify, or delete live chapter records as an exercise.

1. **Verify access:** sign in with a trainer account assigned `President` or `Admin`, open the dashboard, then sign out.
2. **Explore the roster:** search for a name, apply one or more filters, sort a column, clear the filters, and open a member's attendance page. Confirm the count and event order.
3. **Practice event management:** create and edit a practice event, verify its member-facing listing, and inspect (but do not confirm) the delete prompt.
4. **Practice members and attendance:** add a practice member, edit it, add it as an attendee on a practice event, remove the attendance, then delete the member.
5. **Review privileges:** find the privileges page, distinguish grant/revoke actions, and note that self-revocation is unavailable. Do not change real accounts during training.
6. **Review summaries:** choose a school year, compare its totals with an event's expanded attendee list, and inspect the running and grouped summaries.
7. **Sign out:** use **Sign out**, especially on a shared device.

Success means you can locate each tool, understand its data and limitations, and avoid changes to real chapter data during practice.

## Quick reference

| Task | Where | Quick steps |
|---|---|---|
| Sign in as an administrator | `/admin/login` | Use the registered Google account with `President` or `Admin` role |
| Open administrator tools | **Admin dashboard** | Choose members, events, privileges, or event summary |
| Find a member | **Manage members** | Search by name/email and/or filter by classification, role, or major |
| Sort roster | **Manage members** | Choose a column heading; choose it again to reverse |
| Review member attendance | **Manage members** | Choose the member's name |
| Create/update/delete an event | **Manage events** | Add, edit, or delete; verify before irreversible deletion |
| Grant/revoke admin access | **Manage admin privileges** | Confirm the member and role change |
| Review attendance metrics | **Event summary** | Select a school year and choose **Show** |
| Add, edit, or delete a member | **Manage members** | Choose **Add New Member**, or **Edit** / **Delete** on a row |
| Record or remove a check-in | Event detail page | Enter the email under **Add Attendee**, or choose **Remove** |

## Troubleshooting and operating boundaries

| Problem | What to try |
|---|---|
| Google says the account is not registered | Confirm you selected the correct Google email. Ask the person responsible for application setup to check that the email is registered. |
| Administrator access is refused | Sign in with a `President` or `Admin` account. Ask an existing administrator to verify your role if needed. |
| An admin page asks you to sign in or is unavailable | Sign in again and retry. Confirm that the account has an administrator role. |
| The roster is empty or a member is missing | Choose **Clear**, then retry the search. If still missing, contact the person responsible for roster setup; use **Add New Member** if the person is not registered. |
| No members match roster filters | Remove one or more filters or choose **Clear**. |
| An attendance record appears to be missing or incorrect | Check the member's identity and event details, then open the event's detail page and use **Add Attendee** or **Remove** to correct the record. |
| An event cannot be saved | Provide event name, date and time, and event type; read and address the validation messages. |
| A year has no events in its summary | Confirm the selected school year. Future/upcoming events are not included until their scheduled time has passed. |
| A chart group total differs from the annual total | In **By officer in charge**, events with multiple leads appear in every lead's group; those grouped figures are not mutually exclusive. |

When requesting help, include the page, action, and displayed message. Never send passwords, Google verification codes, or unnecessary member information.

### Current feature boundaries

- New members are always created with the `Member` role; officer roles cannot be assigned in the app.
- Member deletion and attendance removal have no in-app undo.
- Admin privileges can be granted or revoked, but this does not delete a member account.
- Event deletion has no in-app undo.

## Terms

- **Administrator:** A member with the `President` or `Admin` role.
- **Attendance record / check-in:** A record associating a member and an event, including the role and time recorded at check-in.
- **Event type / series:** The event's category; repeating events can be grouped by this value in the event summary.
- **Officer lead:** An officer assigned to an event listing.
- **School year:** August 1 through July 31, labeled by the calendar year in which it begins.

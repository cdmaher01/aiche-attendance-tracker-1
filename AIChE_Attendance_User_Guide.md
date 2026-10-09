# AIChE Attendance: User Guide and Training Manual

This guide covers the current AIChE Attendance application for members and administrators. It combines task instructions, a hands-on training path, and a quick reference in one place.

> **Scope note:** This guide describes the workflows currently available in the application. In particular, members can view attendance already recorded for them, but there is no member self-check-in control. Member/officer account management is also not available from the admin dashboard.

## Contents

1. [Getting started](#getting-started)
2. [Task-oriented user guide](#task-oriented-user-guide)
   - [Members](#members)
   - [Administrators](#administrators)
3. [Step-by-step training path](#step-by-step-training-path)
4. [Quick reference](#quick-reference)
5. [Troubleshooting and support](#troubleshooting-and-support)
6. [Terms used in the application](#terms-used-in-the-application)

## Getting started

### What the application is for

AIChE Attendance is used to browse chapter events and review attendance associated with a member account. Administrators can create, update, and delete event listings.

### What you need

- The application address supplied by your chapter or system administrator. `http://localhost:3000` is for a locally running development copy, not necessarily the address for members.
- A Google account whose email has already been registered in the application.
- Administrator access, if you need to manage events. An account needs the `President` or `Admin` role to use the admin dashboard.

There is no public sign-up form. If Google sign-in reports that your account is not registered, contact an AIChE officer or the person responsible for application setup and ask them to confirm that the correct Google email is on file.

### Sign in

1. Open the application and choose **Log in**.
2. Choose the Google account whose email is registered with AIChE.
3. Complete Google's sign-in and consent steps, if requested.
4. On success, members arrive at **My attendance**. Administrators arrive at the admin dashboard.

The **Administrator Login** page uses the same Google sign-in. It is intended for administrator accounts; signing in there with a non-administrator account is refused. If you are already signed in, choose **Sign out** before switching accounts.

### Navigate the site

When signed in, the header provides:

- **AIChE Attendance** — returns to the home page.
- **My attendance** — opens your own attendance dashboard.
- **Events** — opens the chapter event list.
- **Admin dashboard** — appears for administrator accounts.
- **Sign out** — ends the current session.

## Task-oriented user guide

### Members

#### Browse chapter events

1. Sign in.
2. Choose **Events** in the header, or choose **See all events** from the attendance dashboard.
3. Review the events table. It shows date and time, location, description, event name, event type, and officer in charge.
4. Choose an event name to open its detail page.

The list shows 20 events per page. Use **Next** and **Previous** to navigate pages. The default sort is **Newest added**.

#### Sort or filter the event list

On the **Events** page:

1. Choose a **Sort by** option:
   - **Newest added** — most recently added events first.
   - **Event date** — events in chronological date order.
   - **Event type** — grouped by event type, then date.
2. Optionally choose an event **Type**.
3. Optionally choose an **Officer in charge**.
4. Choose **Apply**.
5. Choose **Clear** to remove the filters and return to the unfiltered list.

The page reports how many events are shown out of the total matching the filters. If no events match, clear the filters or adjust your selections.

#### Review your attendance history

1. Choose **My attendance**.
2. Read the **My attendance** count and the table. Each row includes the event name, event date and time, location, and recorded check-in time.
3. Choose an event name to open its detail page.

The attendance list belongs to the signed-in member account. It is ordered with the most recent event first. The **Start date & time** and **End date & time** fields filter by the event's date and time:

1. Enter a start date/time, an end date/time, or both.
2. Choose **Filter**.
3. To broaden the search, remove one or both values and choose **Filter** again.

Only events with an attendance record for your account are listed. If no records match the chosen range, the table is replaced by an empty-state message. If you have never had attendance recorded, the page displays **My attendance (0)** and prompts you to check in at a future event.

#### Check an event's details

Choose an event name from either the event list or your attendance history. The detail page shows the event's date and time, location, type, and description. The current page may also display attendance information for that event; treat attendee information as sensitive and share it only with people authorized to see it.

#### Check in or correct a missing attendance record

The current member interface does not provide a button or form to record a check-in. **My attendance** shows records that already exist; it does not create them. If you attended an event but do not see it in your history, contact an AIChE officer to have the record checked. This guide does not prescribe an in-app check-in procedure because one is not currently available.

### Administrators

#### Open the admin dashboard

1. Sign in with the Google account assigned the `President` or `Admin` role.
2. Choose **Admin dashboard** in the header if it is not already open.
3. Choose **Manage events** to open event administration.

If the administrator dashboard is unavailable, verify with the system administrator that your registered account has an administrator role.

#### View the event-management list

From the admin dashboard, choose **Manage events**. The page lists events with their name, date and time, type, officer lead, and available actions. Choose **Add event** to create a listing, or choose **Edit** on a row to update it.

#### Create an event

1. From **Manage events**, choose **Add event**.
2. Enter the **Event name** and **Date and time**. Both are required.
3. Enter the **Location** and **Description** if known.
4. Choose an **Event type**. A type is required.
5. Optionally choose one or more **Officer leads**.
6. Choose the form's save button.
7. Confirm the event appears in the management list. A validation message will identify fields that need attention if the event cannot be saved.

New event information is used in the member-facing event list and upcoming-events section.

#### Edit an event

1. From **Manage events**, find the event and choose **Edit**.
2. Update the necessary fields. Keep the required event name, date/time, and event type populated.
3. Save the form.
4. Confirm the updated information in the management list or member-facing event list.

#### Delete an event

1. From **Manage events**, locate the event and choose **Delete**.
2. Read the confirmation prompt, which warns that deletion cannot be undone.
3. Confirm only if you are certain the event should be deleted.

Deleting an event removes it from the event list. If you are unsure whether an event should be retained, confirm with the chapter before deleting it.

#### Manage members and officers

The admin dashboard currently shows **Add member / officer** as disabled and labels the feature as coming in a future sprint. Account and role changes therefore need to be handled through the process established by the chapter or the system administrator; they cannot be completed through that dashboard control.

## Step-by-step training path

This path can be completed in a practice environment using a trainer-provided account and sample data. Do not create, edit, or delete live chapter records as a practice exercise.

### Member training

**Step 1 — Sign in**

- Open the supplied application URL and log in with the registered Google account.
- Identify the signed-in email in the header and locate the **My attendance** and **Events** links.
- Success check: you reach your member dashboard and can confirm which account is active.

**Step 2 — Explore the event list**

- Open **Events**.
- Identify each table column.
- Sort by event date, then filter by an event type or officer and apply the filters.
- Clear the filters and use pagination if more than one page is available.
- Success check: you can explain the current sort and filters and return to the unfiltered list.

**Step 3 — Inspect an event**

- Open an event by choosing its name.
- Find its date/time, location, type, and description.
- Treat any displayed attendee information as sensitive.
- Success check: you can return to the event list or use the header to navigate elsewhere.

**Step 4 — Review attendance**

- Open **My attendance** and note the count and the order of the records.
- Filter by a start date/time, an end date/time, and then a range that returns no rows.
- Remove the filters to restore the full history.
- Success check: you understand that this view is scoped to the signed-in account and filters by event date/time.

**Step 5 — Sign out and handle a missing record**

- Choose **Sign out** and verify you return to the home page.
- If training data is missing, explain that members cannot create check-in records in the current interface and should contact an officer.
- Success check: you can end the session and identify the proper next step for an attendance discrepancy.

### Administrator training

**Step 1 — Verify administrator access**

- Sign in with a trainer-provided account that has the `President` or `Admin` role.
- Locate **Admin dashboard** and open it.
- Success check: you can reach the admin dashboard without using another person's account.

**Step 2 — Review event management**

- Open **Manage events**.
- Identify the event fields and the **Edit** and **Delete** actions.
- Success check: you can distinguish the member event list from the administrator's management list.

**Step 3 — Practice creating and editing**

- In a designated practice environment, create an event with a name, date/time, and type; add optional location, description, and officer leads.
- Edit the practice event and confirm the changes.
- Success check: the saved values appear in the management list and the event is visible to members.

**Step 4 — Review deletion and account-management boundaries**

- Review the delete confirmation without deleting a live event.
- Note that deletion is described as irreversible in the application.
- Note that adding members/officers is not currently available from the admin dashboard.
- Success check: you know to verify with the chapter before deleting real records and to use the established external account-management process.

## Quick reference

| Task | Where | Quick steps |
|---|---|---|
| Sign in | Home page / **Log in** | Use the registered Google account |
| Sign out | Header | Choose **Sign out** |
| View attendance | **My attendance** | Open the dashboard; your recorded events appear newest first |
| Filter attendance | **My attendance** | Enter optional start/end date-times, then choose **Filter** |
| Browse events | **Events** | Sort, optionally filter by type/officer, choose **Apply** |
| Clear event filters | **Events** | Choose **Clear** |
| Read event details | Event list or attendance history | Choose the event name |
| Manage events | **Admin dashboard** | Choose **Manage events** |
| Create an event | **Manage events** | **Add event**; name, date/time, and type are required |
| Update an event | **Manage events** | Choose **Edit**, make changes, and save |
| Delete an event | **Manage events** | Choose **Delete** and confirm only when certain |
| Record a member check-in | Not available in the current member UI | Contact an AIChE officer about the record |
| Add a member/officer | Not available in the current admin dashboard | Contact the chapter's system administrator |

### Pages and access

| Page | Address path | Access/use |
|---|---|---|
| Home | `/` | Starting page |
| Member sign-in | `/login` | Google sign-in for registered accounts |
| Administrator sign-in | `/admin/login` | Google sign-in restricted to administrator accounts |
| My attendance | `/dashboard` | Signed-in member's own history |
| Events | `/events` | Event list; sign-in required |
| Event details | `/events/:id` | Details for a selected event |
| Admin dashboard | `/admin/dashboard` | Administrator role required |
| Manage events | `/admin/events` | Administrator event-management list |

## Troubleshooting and support

| Problem | What to try |
|---|---|
| Google says the account is not registered | Confirm the Google account email is the one on file. Ask an AIChE officer or system administrator to verify registration. There is no self-service sign-up. |
| Administrator login says the account has no administrator access | Use **Log in** for member access, or ask the system administrator to verify the account's assigned role. |
| Google sign-in was cancelled or failed | Return to the home page and try again. Complete the Google sign-in flow and select the intended account. |
| A page asks you to sign in | Sign in and retry. Use the header links after authentication. |
| The event list is empty | Choose **Clear** to remove filters. If it remains empty, no events may have been posted. |
| Attendance history is empty or missing an event | Check the date/time filters and clear them. If the event is still missing, contact an officer; members cannot add attendance through the current interface. |
| Event cannot be saved | Check that event name, date/time, and event type are provided, then read the validation messages shown on the form. |
| Admin event controls are not visible | Confirm you are signed in with an account assigned the `President` or `Admin` role. |

When asking for help, include the page you were using, the action you took, and the message displayed. Do not send passwords, Google verification codes, or another member's private information.

## Terms used in the application

- **Member:** A registered account associated with a member record and role.
- **Administrator:** A member with the `President` or `Admin` role; can access the admin dashboard and manage events.
- **Attendance record:** A record associating a member with an event and a check-in time.
- **Officer lead:** An officer assigned to an event listing.
- **Event date and time:** When the event is scheduled to occur; attendance filters use this value.
- **Check-in time:** The recorded time associated with a member's attendance record.
- **Newest added:** Sort order based on when event listings were added, rather than when the event occurs.

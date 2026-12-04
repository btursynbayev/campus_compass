# Final project proposal — individual submission approval pending

**Status: not approved yet.** Present this proposal to the instructor and get written approval for an individual project and any replacement for pair-specific requirements before submission. Do not treat this draft as approval.

## Student and purpose

- Student: **Tursunbayev Bakdaulet**
- Requested team size: 1
- Product: **Study Buddy** helps a university student discover books for a course and turn them into a manageable study plan.

## Features and ownership

The student listed above proposes to design, implement, test and document all features:

1. Book catalogue and details using the public Open Library Search API.
2. Study-session planner with create, read, update and delete operations.
3. Profile, local demo sign-in, settings, camera photo, secure token storage and About screen.
4. Android release build and required evidence.

## Screens

Sign in; book catalogue with loading, error, empty and data states; book details; session list; create/edit session form; settings/profile; About.

## Data and backend

- Public catalogue: Open Library Search API, `https://openlibrary.org/search.json?q=...`.
- CRUD provider: MockAPI.io project `Study Buddy`.
- Host: `6b12dc87346a7b14ea757565.mockapi.io`.
- Resource path: `/sessions`.
- Required collection operations: `GET /sessions`, `GET /sessions/{id}`, `POST /sessions`, `PUT /sessions/{id}`, and `DELETE /sessions/{id}`.
- A session contains `title` (string), `subject` (string), `startsAt` (ISO 8601 string), `durationMinutes` (number), and `book` (nested object or null). The server supplies the string `id`.
- The student reports running all six Postman requests. Attach the successful run and response screenshots under `docs/postman/` so the result is reviewable.

## Storage and device feature

The app stores its demo token securely, dark mode and default filter in preferences, the last good catalogue response and a copied profile photo in app storage. The camera permission is requested when the user chooses the camera action.

## Requested instructor decisions

Please confirm in writing:

1. Whether a one-student submission is allowed.
2. Which pair-only requirements (teammate review, ownership split and contribution percentages) are waived or replaced, and what evidence is expected instead.
3. Whether Android-only physical-device evidence is acceptable for this course.

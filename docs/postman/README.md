# Postman CRUD check

Import `Study_Buddy_MockAPI.postman_collection.json` in Postman. The collection variables already contain the host and `/sessions` path from the supplied MockAPI screenshot.

Before running, open the MockAPI `sessions` resource and confirm it accepts these fields: `title` and `subject` as text, `startsAt` as ISO 8601 text, `durationMinutes` as a number, and `book` as a nullable object. The screenshot only proves that the resource exists and currently has zero records.

Open the collection's **Run** action and run requests in order. The POST test captures the server-generated ID; later requests use it for read, update and delete. A passing run should show all six requests passing and leave the collection empty. If POST rejects `book: null`, or the service returns a status different from the documented contract, stop and send the response/status screenshot so the API model can be adjusted instead of hiding the mismatch.

Save screenshots of the endpoint, successful requests/statuses, and final test results under this folder if the course brief requires Postman evidence. Do not include account tokens or passwords in screenshots.

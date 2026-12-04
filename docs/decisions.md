# Design decisions

These decisions describe the implementation maintained by Tursunbayev Bakdaulet. They are design rationale for the defence, not claims of a pair discussion.

1. Use Open Library for the public catalogue — owner: `Tursunbayev Bakdaulet`; rejected a locally invented catalogue because it would not demonstrate a public API.
2. Keep sessions in a separate CRUD resource — owner: `Tursunbayev Bakdaulet`; rejected writing to Open Library because its search API is read-only for this use.
3. Default to deterministic fakes — owner: `Tursunbayev Bakdaulet`; rejected making the exam demo depend on a working Wi-Fi connection.
4. Put transport behind one `ApiClient` and repository interfaces — owner: `Tursunbayev Bakdaulet`; rejected calling HTTP directly from screens because that spreads error handling.
5. Use one `ChangeNotifier` per feature — owner: `Tursunbayev Bakdaulet`; rejected a global mutable app model because it mixes unrelated screen state.
6. Keep API errors as a sealed set — owner: `Tursunbayev Bakdaulet`; rejected string-only errors because screens could not handle status cases exhaustively.
7. Put the token in secure storage — owner: `Tursunbayev Bakdaulet`; rejected shared preferences because the token is sensitive.
8. Put theme and filter preferences in shared preferences — owner: `Tursunbayev Bakdaulet`; rejected a settings file because these are small key/value choices.
9. Cache the last catalogue response in app documents — owner: `Tursunbayev Bakdaulet`; rejected temporary storage because the offline list must survive app cleanup.
10. Store the profile photo in app documents — owner: `Tursunbayev Bakdaulet`; rejected keeping the picker’s temporary path because it may disappear after restart.
11. Search when the user submits — owner: `Tursunbayev Bakdaulet`; rejected one HTTP request per typed character because it creates noisy traffic.
12. Switch lists to a grid at 600 logical pixels — owner: `Tursunbayev Bakdaulet`; rejected keeping a narrow single column on tablet-sized screens.
13. Confirm before session deletion — owner: `Tursunbayev Bakdaulet`; rejected immediate deletion because it is easy to tap by mistake.
14. Keep form fields and validation in one form screen — owner: `Tursunbayev Bakdaulet`; rejected separate create/edit pages because they duplicate the same rules.
15. Open book links with the platform browser — owner: `Tursunbayev Bakdaulet`; rejected embedding a webview because the app only needs to hand off an HTTPS URL.

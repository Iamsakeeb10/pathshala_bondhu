# Pathshala Bondhu

Flutter school communication app. State uses Provider (`ChangeNotifier`), routing uses `go_router`, and HTTP uses Dio.

## Keep context small

- Search with grep or glob inside the relevant `lib/features/<feature>/` directory, then read only the matching line ranges.
- Skip `build/`, `.dart_tool/`, `.gradle/`, `Pods/`, platform folders, `design_system_starter/`, lockfiles, images, fonts, and the root HTML mockups unless the task names them.
- `API.md`, `ADMIN_APP_IMPLEMENTATION_PLAN.md`, `FEATURE_GAP_COMPARISON.md`, and `docs/` are large. Search for the needed section and read only that range.
- `lib/shared/localization/app_localizations.dart` is large. Search for the key instead of reading the file. Add new user-facing strings to both the `en` and `bn` maps.
- Keep replies short, and avoid repeating file contents or command output.
- Use subagents only for broad searches that would otherwise fill the conversation.

## Code

- Feature code lives in `lib/features/<feature>/`, with `data`, `models`, `provider` or `providers`, and `ui` or `presentation`. Shared code lives in `lib/core`, `lib/shared`, and `lib/app`.
- Put API paths in `lib/core/network/api_endpoints.dart`. Follow the existing Dio client, and keep API code aligned with the documented API.
- Match existing naming, documentation comments, theme tokens in `lib/app/theme`, and shared widgets in `lib/shared/widgets`.
- Ask before adding dependencies or making breaking API changes. Commit only when asked.
- Do not install, launch, rebuild, or screenshot the app on a phone or emulator unless asked. Skip `flutter run`, `flutter install`, and `adb install`.

## Verify

- Format changed Dart files with `dart format`.
- Run `flutter analyze` for the changed files, and run the related tests under `test/` when behavior changes.
- Finish with a short summary of the change and the check result.

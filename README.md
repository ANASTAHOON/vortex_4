# Vortex Notes

A polished personal notes manager built in Flutter for the VortexTech App Development Internship, Week 4 Advanced task. It uses a clean, Material 3 interface and safely persists every note on-device.

## Features

- Create, read, edit, delete, search, and clear notes.
- Three connected app experiences: Home, Note Detail, and Settings, plus a dedicated editor.
- Navigator routes with complete `NoteModel` objects passed between screens.
- JSON persistence using `shared_preferences`; notes remain after an app restart.
- Dark-mode preference persistence, pull-to-refresh, form validation, error feedback, confirmation dialogs, Hero transitions, and responsive layouts.

## Architecture

The app keeps responsibilities small and clear:

- `models/` contains the immutable `NoteModel` serialization contract.
- `services/` owns SharedPreferences and JSON storage operations.
- `screens/` contains feature-focused UI flows.
- `widgets/` and `dialogs/` hold reusable presentation elements.
- `core/theme/` provides the shared Material 3 theme and color system.

## Folder structure

```text
lib/
  core/theme/       Shared Material 3 theme
  models/           NoteModel
  services/         StorageService
  screens/          Home, editor, detail, and settings flows
  widgets/          Reusable UI components
  dialogs/          Destructive-action confirmation dialog
```

## Packages

- `shared_preferences` for device-local JSON storage and the saved theme preference.
- `uuid` for collision-resistant note identifiers.

## Run locally

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) and connect a device or start an emulator.
2. From this project directory, run:

   ```bash
   flutter pub get
   flutter run
   ```

3. Use the `New note` button to create a note. Close and reopen the app to confirm persistence.

## Demo checklist

For a clear submission recording or screenshot sequence, show:

1. Creating a note from the Home screen.
2. Opening it in Detail, editing it, and returning to the refreshed list.
3. Searching for the note.
4. Opening Settings, toggling dark mode, and viewing the note count.
5. Fully restarting the application with the note still present.

## Screenshots

Add screenshots or a short demo video link here before submitting to GitHub.

## Future improvements

- Folders, tags, and pinned notes.
- Export and import notes.
- Rich-text editing and attachments.
- Automated widget and integration test coverage.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note_model.dart';

class StorageException implements Exception {
  const StorageException(this.message);
  final String message;

  @override
  String toString() => message;
}

class StorageService {
  static const _notesKey = 'saved_notes_v1';
  static const _darkModeKey = 'dark_mode_enabled';

  Future<List<NoteModel>> loadNotes() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final rawNotes = preferences.getString(_notesKey);
      if (rawNotes == null || rawNotes.isEmpty) return [];
      final decoded = jsonDecode(rawNotes) as List<dynamic>;
      final notes = decoded
          .map((item) => NoteModel.fromJson(item as Map<String, dynamic>))
          .toList();
      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return notes;
    } catch (_) {
      throw const StorageException(
        'Your notes could not be loaded. Please try again.',
      );
    }
  }

  Future<void> saveNotes(List<NoteModel> notes) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        _notesKey,
        jsonEncode(notes.map((note) => note.toJson()).toList()),
      );
      if (!saved) {
        throw const StorageException('Your changes could not be saved.');
      }
    } on StorageException {
      rethrow;
    } catch (_) {
      throw const StorageException('Your changes could not be saved.');
    }
  }

  Future<List<NoteModel>> addNote(NoteModel note) async {
    final notes = await loadNotes();
    await saveNotes([note, ...notes]);
    return loadNotes();
  }

  Future<List<NoteModel>> updateNote(NoteModel note) async {
    final notes = await loadNotes();
    await saveNotes([
      for (final item in notes)
        if (item.id == note.id) note else item,
    ]);
    return loadNotes();
  }

  Future<List<NoteModel>> deleteNote(String id) async {
    final notes = await loadNotes();
    await saveNotes(notes.where((note) => note.id != id).toList());
    return loadNotes();
  }

  Future<void> clearAll() => saveNotes([]);

  Future<bool> loadDarkMode() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_darkModeKey) ?? false;
  }

  Future<void> saveDarkMode(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_darkModeKey, value);
  }
}

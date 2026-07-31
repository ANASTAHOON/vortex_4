import 'package:test/test.dart';
import 'package:vortextech_appdev_week4/models/note_model.dart';

void main() {
  test('serializes and restores a note', () {
    final note = NoteModel(
      id: '1',
      title: 'Plan',
      description: 'Ship the app',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026, 1, 2),
    );
    final restored = NoteModel.fromJson(note.toJson());
    expect(restored.title, 'Plan');
    expect(restored.updatedAt, DateTime(2026, 1, 2));
  });
}

import 'package:sqflite/sqflite.dart';

import '../../models/exercise.dart';

class ExerciseRepository {
  const ExerciseRepository(this._database);

  final Future<Database> _database;

  Future<List<Exercise>> getAllExercises({
    String? search,
    String? targetMuscle,
  }) async {
    final db = await _database;
    final normalizedSearch = search?.trim();
    final normalizedMuscle = targetMuscle?.trim();
    final conditions = <String>[];
    final arguments = <Object>[];

    if (normalizedSearch != null && normalizedSearch.isNotEmpty) {
      conditions.add('name LIKE ?');
      arguments.add('%$normalizedSearch%');
    }
    if (normalizedMuscle != null && normalizedMuscle.isNotEmpty) {
      conditions.add('muscle COLLATE NOCASE = ?');
      arguments.add(normalizedMuscle);
    }

    final rows = await db.query(
      'exercises',
      columns: const ['id', 'name', 'muscle'],
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map(Exercise.fromMap).toList(growable: false);
  }

  Future<int> createExercise({
    required String name,
    required String muscle,
  }) async {
    final db = await _database;
    return db.insert('exercises', {'name': name.trim(), 'muscle': muscle});
  }

  Future<int> updateExercise({
    required int id,
    required String name,
    required String muscle,
  }) async {
    final db = await _database;
    return db.update(
      'exercises',
      {'name': name.trim(), 'muscle': muscle},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteExercise(int id) async {
    final db = await _database;
    return db.delete('exercises', where: 'id = ?', whereArgs: [id]);
  }
}

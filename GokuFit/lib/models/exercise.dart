class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscle,
  });

  final int id;
  final String name;
  final String muscle;

  factory Exercise.fromMap(Map<String, Object?> map) => Exercise(
        id: map['id']! as int,
        name: map['name']! as String,
        muscle: map['muscle']! as String,
      );
}

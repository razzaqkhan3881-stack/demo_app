class Bmi {
  final int? id; // Add an optional ID field
  final String name;
  final double height;
  final double weight;
  Bmi({
    this.id,
    required this.name,
    required this.height,
    required this.weight,
  });
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'height': height,
      'weight': weight,
    };
  }

  factory Bmi.fromMap(Map<String, dynamic> map) {
    return Bmi(
      id: map['id'] as int?,
      name: map['name'] as String,
      height: (map['height'] as num).toDouble(),
      weight: (map['weight'] as num).toDouble(),
    );
  }
}

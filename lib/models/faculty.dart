class Faculty {
  final int? id;
  final String name;
  final String dept;
  final String email;
  final String? photoPath;

  const Faculty({
    this.id,
    required this.name,
    required this.dept,
    required this.email,
    this.photoPath,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'dept': dept,
    'email': email,
    'photo_path': photoPath,
  };

  factory Faculty.fromMap(Map<String, dynamic> map) => Faculty(
    id: map['id'] as int?,
    name: map['name'] as String,
    dept: map['dept'] as String,
    email: map['email'] as String,
    photoPath: map['photo_path'] as String?,
  );
}

class Student {
  final String name;
  final String email;
  final String rollNo;
  final String? photoUrl;

  Student({
    required this.name,
    required this.email,
    required this.rollNo,
    this.photoUrl,
  });
}

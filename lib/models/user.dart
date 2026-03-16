class User {
  final int? id;
  final String name;
  final String email;
  final int age;
  final String gender;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    age: json['age'],
    gender: json['gender'],
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'age': age,
    'gender': gender,
  };
}

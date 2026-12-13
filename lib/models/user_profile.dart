class UserProfile {
  final String name, email, sex;
  final double weight, height, age;

  const UserProfile(
      {required this.name,
      required this.email,
      required this.weight,
      required this.height,
      required this.age,
      required this.sex});

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String,
        email: json['email'] as String? ?? '',
        weight: (json['weight'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        age: (json['age'] as num).toDouble(),
        sex: json['sex'] as String? ?? 'male',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'weight': weight,
        'height': height,
        'age': age,
        'sex': sex,
      };
}

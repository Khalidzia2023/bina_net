class BUserModel {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String phone;
  final String profile;

  BUserModel({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.phone,
    required this.profile,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
      'phone': phone,
      'profile': profile,
    };
  }

  factory BUserModel.fromMap(Map<String, dynamic> map) {
    return BUserModel(
      id: map['id'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      email: map['email'],
      password: map['password'],
      phone: map['phone'],
      profile: map['profile'],
    );
  }
}

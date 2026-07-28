class UserModel {
  final String id;
  final String name;
  final String email;
  final String? nim;
  final String? major;
  final String? semester;
  final String? university;
  final String? phone;
  final String? address;
  final String? birthDate;
  final String? profilePhoto;
  final String? token;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.nim,
    this.major,
    this.semester,
    this.university,
    this.phone,
    this.address,
    this.birthDate,
    this.profilePhoto,
    this.token,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'nim': nim,
      'major': major,
      'semester': semester,
      'university': university,
      'phone': phone,
      'address': address,
      'birthDate': birthDate,
      'profilePhoto': profilePhoto,
      'token': token,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      nim: map['nim'],
      major: map['major'],
      semester: map['semester'],
      university: map['university'],
      phone: map['phone'],
      address: map['address'],
      birthDate: map['birthDate'],
      profilePhoto: map['profilePhoto'],
      token: map['token'],
    );
  }
}

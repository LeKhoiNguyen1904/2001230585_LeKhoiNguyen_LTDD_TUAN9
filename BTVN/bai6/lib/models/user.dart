class User {
  int? id;
  String userId;      // Mã người dùng
  String name;        // Họ tên
  String email;       // Email
  String password;    // Mật khẩu
  String dateOfBirth; // Ngày sinh
  String country;     // Quốc gia
  String? avatarPath; // Đường dẫn ảnh đại diện

  User({
    this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.password,
    required this.dateOfBirth,
    required this.country,
    this.avatarPath,
  });

  // Chuyển từ Map thành User
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      userId: map['user_id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      dateOfBirth: map['date_of_birth'],
      country: map['country'],
      avatarPath: map['avatar_path'],
    );
  }

  // Chuyển từ User thành Map (để lưu vào DB)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'email': email,
      'password': password,
      'date_of_birth': dateOfBirth,
      'country': country,
      'avatar_path': avatarPath,
    };
  }
}
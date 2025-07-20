class UserModel {
  String id;
  String name;
  String phone;
  String email;
  String role;
  String? employeeCode; // employeeCode ໃຫ້ເປັນnullable

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    this.employeeCode, // 
  });

 
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      if (employeeCode != null) 'employeeCode': employeeCode, // 
    };
  }

  //
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      role: json['role'],
      employeeCode: json['employeeCode'], // ໂຫລດ employeeCode 
    );
  }
}

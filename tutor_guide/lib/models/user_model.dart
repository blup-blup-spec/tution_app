class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'teacher', 'student'
  final String? rollNumber; // student only
  final String? className; // student only
  final bool approved; // student only — teacher sets to true
  final String status; // 'pending', 'active', 'removed'

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.rollNumber,
    this.className,
    this.approved = true, // teachers are auto-approved
    this.status = 'active',
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'student',
      rollNumber: map['rollNumber'],
      className: map['className'],
      approved: map['approved'] ?? (map['role'] == 'teacher' ? true : false),
      status: map['status'] ?? (map['approved'] == true ? 'active' : 'pending'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'approved': approved,
      'status': status,
      if (rollNumber != null) 'rollNumber': rollNumber,
      if (className != null) 'className': className,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isTeacher => role == 'teacher';
  bool get isStudent => role == 'student';
  bool get isPendingApproval => isStudent && !approved;
  bool get isRemoved => status == 'removed';
  bool get isActive => status == 'active' && approved;
  bool get isPending =>
      status == 'pending' || (!approved && status != 'removed');
}

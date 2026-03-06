class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? bio;
  final String? phone;
  final String? department;
  final String? studentId;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.bio,
    this.phone,
    this.department,
    this.studentId,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      bio: json['bio'],
      phone: json['phone'],
      department: json['department'],
      studentId: json['student_id'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isTeacher => role == 'teacher';
  bool get isStudent => role == 'student';
}

class Project {
  final int id;
  final String title;
  final String? description;
  final String? researchField;
  final int? studentId;
  final int? teacherId;
  final String status;
  final double? grade;
  final String? startDate;
  final String? submissionDeadline;
  final String? createdAt;
  final String? updatedAt;
  final User? student;
  final User? teacher;
  final List<Submission> submissions;
  final List<Comment> comments;

  Project({
    required this.id,
    required this.title,
    this.description,
    this.researchField,
    this.studentId,
    this.teacherId,
    this.status = 'draft',
    this.grade,
    this.startDate,
    this.submissionDeadline,
    this.createdAt,
    this.updatedAt,
    this.student,
    this.teacher,
    this.submissions = const [],
    this.comments = const [],
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      researchField: json['research_field'],
      studentId: json['student_id'],
      teacherId: json['teacher_id'],
      status: json['status'] ?? 'draft',
      grade: json['grade'] != null ? (json['grade'] as num).toDouble() : null,
      startDate: json['start_date'],
      submissionDeadline: json['submission_deadline'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      student: json['student'] != null ? User.fromJson(json['student']) : null,
      teacher: json['teacher'] != null ? User.fromJson(json['teacher']) : null,
      submissions: json['submissions'] != null
          ? (json['submissions'] as List)
                .map((s) => Submission.fromJson(s))
                .toList()
          : [],
      comments: json['comments'] != null
          ? (json['comments'] as List).map((c) => Comment.fromJson(c)).toList()
          : [],
    );
  }
}

class Submission {
  final int id;
  final int projectId;
  final String? fileName;
  final int? fileSize;
  final String? submissionType;
  final int version;
  final String status;
  final String? notes;
  final String? createdAt;

  Submission({
    required this.id,
    required this.projectId,
    this.fileName,
    this.fileSize,
    this.submissionType,
    this.version = 1,
    this.status = 'pending',
    this.notes,
    this.createdAt,
  });

  factory Submission.fromJson(Map<String, dynamic> json) {
    return Submission(
      id: json['id'] ?? 0,
      projectId: json['project_id'] ?? 0,
      fileName: json['file_name'],
      fileSize: json['file_size'],
      submissionType: json['submission_type'],
      version: json['version'] ?? 1,
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      createdAt: json['created_at'],
    );
  }

  String get fileSizeFormatted {
    if (fileSize == null) return '';
    if (fileSize! < 1024) return '$fileSize B';
    if (fileSize! < 1048576)
      return '${(fileSize! / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize! / 1048576).toStringAsFixed(1)} MB';
  }
}

class Comment {
  final int id;
  final int projectId;
  final int userId;
  final String content;
  final String commentType;
  final String? createdAt;
  final User? user;

  Comment({
    required this.id,
    required this.projectId,
    required this.userId,
    required this.content,
    this.commentType = 'general',
    this.createdAt,
    this.user,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? 0,
      projectId: json['project_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      content: json['content'] ?? '',
      commentType: json['comment_type'] ?? 'general',
      createdAt: json['created_at'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}

class AuditLog {
  final int id;
  final int? userId;
  final String action;
  final String? description;
  final String? resourceType;
  final int? resourceId;
  final String? timestamp;

  AuditLog({
    required this.id,
    this.userId,
    required this.action,
    this.description,
    this.resourceType,
    this.resourceId,
    this.timestamp,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'] ?? 0,
      userId: json['user_id'],
      action: json['action'] ?? '',
      description: json['description'],
      resourceType: json['resource_type'],
      resourceId: json['resource_id'],
      timestamp: json['timestamp'],
    );
  }
}

class ContactMessage {
  final int id;
  final String? contactType;
  final String? subject;
  final String? priority;
  final String? category;
  final String? message;
  final String? email;
  final String? phone;
  final bool? wantFollowup;
  final String status;
  final String? createdAt;
  final String? respondedAt;
  final String? response;

  ContactMessage({
    required this.id,
    this.contactType,
    this.subject,
    this.priority,
    this.category,
    this.message,
    this.email,
    this.phone,
    this.wantFollowup,
    this.status = 'pending',
    this.createdAt,
    this.respondedAt,
    this.response,
  });

  factory ContactMessage.fromJson(Map<String, dynamic> json) {
    return ContactMessage(
      id: json['id'] ?? 0,
      contactType: json['contact_type'],
      subject: json['subject'],
      priority: json['priority'],
      category: json['category'],
      message: json['message'],
      email: json['email'],
      phone: json['phone'],
      wantFollowup: json['want_followup'],
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'],
      respondedAt: json['responded_at'],
      response: json['response'],
    );
  }
}

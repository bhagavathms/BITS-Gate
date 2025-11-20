/// MongoDB Schema for Gate Pass
/// Collection: gate_passes
class GatePassModel {
  final String id; // passId
  final String? shortId; // 6-character short ID for QR
  final DateTime createdAt;
  final StudentInfo student;
  final VisitorInfo primaryVisitor;
  final List<AdditionalVisitor> additionalVisitors;
  final int totalVisitors;
  final String reason;
  final String status; // 'created', 'entered', 'exited', 'expired'
  final DateTime? enteredAt; // Timestamp when scanned at entry
  final DateTime? exitedAt; // Timestamp when scanned at exit
  final DateTime expiresAt; // Auto-calculated as createdAt + 48 hours

  GatePassModel({
    required this.id,
    this.shortId,
    required this.createdAt,
    required this.student,
    required this.primaryVisitor,
    required this.additionalVisitors,
    required this.totalVisitors,
    required this.reason,
    this.status = 'created',
    this.enteredAt,
    this.exitedAt,
    DateTime? expiresAt,
  }) : expiresAt = expiresAt ?? createdAt.add(const Duration(hours: 48));

  // Convert to MongoDB JSON format
  Map<String, dynamic> toJson() {
    return {
      'passId': id,
      'shortId': shortId,
      'createdAt': createdAt.toIso8601String(),
      'student': student.toJson(),
      'primaryVisitor': primaryVisitor.toJson(),
      'additionalVisitors': additionalVisitors.map((v) => v.toJson()).toList(),
      'totalVisitors': totalVisitors,
      'reason': reason,
      'status': status,
      'enteredAt': enteredAt?.toIso8601String(),
      'exitedAt': exitedAt?.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  // Create from MongoDB JSON
  factory GatePassModel.fromJson(Map<String, dynamic> json) {
    return GatePassModel(
      id: json['passId'] ?? json['_id'] ?? '',
      shortId: json['shortId'] as String?,
      createdAt: DateTime.parse(json['createdAt']),
      student: StudentInfo.fromJson(json['student']),
      primaryVisitor: VisitorInfo.fromJson(json['primaryVisitor']),
      additionalVisitors: (json['additionalVisitors'] as List?)
              ?.map((v) => AdditionalVisitor.fromJson(v))
              .toList() ??
          [],
      totalVisitors: json['totalVisitors'] is int 
          ? json['totalVisitors'] 
          : int.tryParse(json['totalVisitors'].toString()) ?? 0,
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'created',
      enteredAt: json['enteredAt'] != null ? DateTime.parse(json['enteredAt']) : null,
      exitedAt: json['exitedAt'] != null ? DateTime.parse(json['exitedAt']) : null,
      expiresAt: json['expiresAt'] != null ? DateTime.parse(json['expiresAt']) : null,
    );
  }

  // Create from existing passData map
  factory GatePassModel.fromPassData(Map<String, dynamic> passData) {
    return GatePassModel(
      id: passData['id'] ?? '',
      shortId: passData['shortId'] as String?,
      createdAt: DateTime.parse(passData['createdAt']),
      student: StudentInfo.fromMap(passData['student']),
      primaryVisitor: VisitorInfo.fromMap(passData['visitor']),
      additionalVisitors: (passData['additionalVisitors'] as List?)
              ?.map((v) => AdditionalVisitor.fromMap(v))
              .toList() ??
          [],
      totalVisitors: passData['totalVisitors'] is int
          ? passData['totalVisitors']
          : int.tryParse(passData['totalVisitors'].toString()) ?? 0,
      reason: passData['reason'] ?? '',
      status: passData['status'] ?? 'created',
      enteredAt: passData['enteredAt'] != null ? DateTime.parse(passData['enteredAt']) : null,
      exitedAt: passData['exitedAt'] != null ? DateTime.parse(passData['exitedAt']) : null,
    );
  }
}

/// Student Information Schema
class StudentInfo {
  final String name;
  final String rollNo;
  final String email;

  StudentInfo({
    required this.name,
    required this.rollNo,
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'rollNo': rollNo,
      'email': email,
    };
  }

  factory StudentInfo.fromJson(Map<String, dynamic> json) {
    return StudentInfo(
      name: json['name'] ?? '',
      rollNo: json['rollNo'] ?? json['roll'] ?? '',
      email: json['email'] ?? '',
    );
  }

  factory StudentInfo.fromMap(Map<String, dynamic> map) {
    return StudentInfo(
      name: map['name'] ?? '',
      rollNo: map['roll'] ?? map['rollNo'] ?? '',
      email: map['email'] ?? '',
    );
  }
}

/// Primary Visitor Information Schema
class VisitorInfo {
  final String name;
  final String role; // Parent, Friend, Relative, etc.

  VisitorInfo({
    required this.name,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'role': role,
    };
  }

  factory VisitorInfo.fromJson(Map<String, dynamic> json) {
    return VisitorInfo(
      name: json['name'] ?? '',
      role: json['role'] ?? '',
    );
  }

  factory VisitorInfo.fromMap(Map<String, dynamic> map) {
    return VisitorInfo(
      name: map['name'] ?? '',
      role: map['role'] ?? '',
    );
  }
}

/// Additional Visitor Schema
class AdditionalVisitor {
  final String name;
  final String role;

  AdditionalVisitor({
    required this.name,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'role': role,
    };
  }

  factory AdditionalVisitor.fromJson(Map<String, dynamic> json) {
    return AdditionalVisitor(
      name: json['name'] ?? '',
      role: json['role'] ?? '',
    );
  }

  factory AdditionalVisitor.fromMap(Map<String, dynamic> map) {
    return AdditionalVisitor(
      name: map['name'] ?? '',
      role: map['role'] ?? '',
    );
  }
}

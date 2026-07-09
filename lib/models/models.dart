import 'dart:convert';

class FamilyModel {
  final String id;
  final String headName;
  final String phone;
  final List<String> members;
  final double savingsTarget;
  final String targetType; // 'Kambing', '1/7 Sapi', 'Sapi Utuh'
  final DateTime joinDate;
  final String rt;

  FamilyModel({
    required this.id,
    required this.headName,
    required this.phone,
    required this.members,
    required this.savingsTarget,
    required this.targetType,
    required this.joinDate,
    this.rt = 'RT 01',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'headName': headName,
      'phone': phone,
      'members': members,
      'savingsTarget': savingsTarget,
      'targetType': targetType,
      'joinDate': joinDate.toIso8601String(),
      'rt': rt,
    };
  }

  factory FamilyModel.fromMap(Map<String, dynamic> map) {
    return FamilyModel(
      id: map['id'] ?? '',
      headName: map['headName'] ?? '',
      phone: map['phone'] ?? '',
      members: List<String>.from(map['members'] ?? []),
      savingsTarget: (map['savingsTarget'] ?? 0.0).toDouble(),
      targetType: map['targetType'] ?? 'Kambing',
      joinDate: DateTime.parse(
        map['joinDate'] ?? DateTime.now().toIso8601String(),
      ),
      rt: map['rt'] ?? 'RT 01',
    );
  }

  String toJson() => json.encode(toMap());

  factory FamilyModel.fromJson(String source) =>
      FamilyModel.fromMap(json.decode(source));
}

class TransactionModel {
  final String id;
  final String familyId;
  final String familyName;
  final String type; // 'Setoran' or 'Penarikan'
  final double amount;
  final DateTime date;
  final String status; // 'Pending', 'Approved', 'Rejected'
  final String notes;
  final String?
  receiptImage; // Base64 or mock string path for visual receipt upload
  final String rt;

  TransactionModel({
    required this.id,
    required this.familyId,
    required this.familyName,
    required this.type,
    required this.amount,
    required this.date,
    required this.status,
    required this.notes,
    this.receiptImage,
    this.rt = 'RT 01',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'familyId': familyId,
      'familyName': familyName,
      'type': type,
      'amount': amount,
      'date': date.toIso8601String(),
      'status': status,
      'notes': notes,
      'receiptImage': receiptImage,
      'rt': rt,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? '',
      familyId: map['familyId'] ?? '',
      familyName: map['familyName'] ?? '',
      type: map['type'] ?? 'Setoran',
      amount: (map['amount'] ?? 0.0).toDouble(),
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      status: map['status'] ?? 'Approved',
      notes: map['notes'] ?? '',
      receiptImage: map['receiptImage'],
      rt: map['rt'] ?? 'RT 01',
    );
  }

  String toJson() => json.encode(toMap());

  factory TransactionModel.fromJson(String source) =>
      TransactionModel.fromMap(json.decode(source));

  TransactionModel copyWith({
    String? id,
    String? familyId,
    String? familyName,
    String? type,
    double? amount,
    DateTime? date,
    String? status,
    String? notes,
    String? receiptImage,
    String? rt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      familyName: familyName ?? this.familyName,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      receiptImage: receiptImage ?? this.receiptImage,
      rt: rt ?? this.rt,
    );
  }
}

class AnnouncementModel {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final bool isImportant;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.isImportant,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date.toIso8601String(),
      'isImportant': isImportant,
    };
  }

  factory AnnouncementModel.fromMap(Map<String, dynamic> map) {
    return AnnouncementModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      isImportant: map['isImportant'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory AnnouncementModel.fromJson(String source) =>
      AnnouncementModel.fromMap(json.decode(source));
}

import 'package:cloud_firestore/cloud_firestore.dart';

import 'item_status.dart';

/// Objet perdu, trouvé ou rendu, appartenant à un seul utilisateur.
class LostFoundItem {
  const LostFoundItem({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.photoUrl,
  });

  final String id;
  final String ownerId;
  final String title;
  final String description;
  final String category;
  final String location;
  final ItemStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? photoUrl;

  LostFoundItem copyWith({
    String? title,
    String? description,
    String? category,
    String? location,
    ItemStatus? status,
    DateTime? updatedAt,
    String? photoUrl,
  }) {
    return LostFoundItem(
      id: id,
      ownerId: ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  factory LostFoundItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return LostFoundItem(
      id: doc.id,
      ownerId: (data['ownerId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      category: (data['category'] as String?) ?? 'Autre',
      location: (data['location'] as String?) ?? '',
      status: ItemStatus.fromCode(data['status'] as String?),
      createdAt: _readDate(data['createdAt']),
      updatedAt: _readDate(data['updatedAt']),
      photoUrl: data['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'ownerId': ownerId,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'status': status.code,
      'photoUrl': photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime _readDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return DateTime.now();
  }
}

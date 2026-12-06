import 'package:equatable/equatable.dart';

class MediaAttachment extends Equatable {
  const MediaAttachment({required this.path, required this.isVideo});

  final String path;
  final bool isVideo;

  factory MediaAttachment.fromMap(Map<String, Object?> map) {
    return MediaAttachment(
      path: map['path'] as String,
      isVideo: (map['is_video'] as int) == 1,
    );
  }

  Map<String, Object?> toMap(int feedbackId) {
    return {
      'feedback_id': feedbackId,
      'path': path,
      'is_video': isVideo ? 1 : 0,
    };
  }

  @override
  List<Object?> get props => [path, isVideo];
}

class FeedbackEntry extends Equatable {
  const FeedbackEntry({
    this.id,
    required this.ownerEmail,
    required this.userName,
    required this.userEmail,
    required this.userContact,
    required this.category,
    required this.description,
    required this.deviceInfo,
    required this.createdAt,
    this.media = const [],
  });

  final int? id;
  final String ownerEmail;
  final String userName;
  final String userEmail;
  final String userContact;
  final String category;
  final String description;
  final String deviceInfo;
  final DateTime createdAt;
  final List<MediaAttachment> media;

  factory FeedbackEntry.fromMap(
    Map<String, Object?> map,
    List<MediaAttachment> media,
  ) {
    return FeedbackEntry(
      id: map['id'] as int,
      ownerEmail: map['owner_email'] as String,
      userName: map['user_name'] as String,
      userEmail: map['user_email'] as String,
      userContact: map['user_contact'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      deviceInfo: map['device_info'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      media: media,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'owner_email': ownerEmail,
      'user_name': userName,
      'user_email': userEmail,
      'user_contact': userContact,
      'category': category,
      'description': description,
      'device_info': deviceInfo,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  @override
  List<Object?> get props => [
        id,
        ownerEmail,
        userName,
        userEmail,
        userContact,
        category,
        description,
        deviceInfo,
        createdAt,
        media,
      ];
}

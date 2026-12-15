import 'dart:io';

/// Represents an idle/tapping advertisement slide returned by `POST /setups/get_ads`
/// (`TappingAds` model on `rfid_adjustment`).
class TappingAdModel {
  final int id;
  final String branchCode;
  final String content; // Media URL (image or video)
  final int duration; // Display duration in seconds for image slides (default 5)
  final int sequence; // Display order ascending
  final String type; // 'image', 'video', or 'unknown'
  final String? localFilePath; // Cached local path for instant & offline playback

  const TappingAdModel({
    required this.id,
    this.branchCode = '',
    required this.content,
    this.duration = 5,
    this.sequence = 0,
    this.type = 'unknown',
    this.localFilePath,
  });

  bool get isImage {
    if (type.toLowerCase() == 'image') return true;
    final cleanUrl = content.split('?').first.toLowerCase();
    return RegExp(r'\.(jpg|jpeg|png|gif|webp|bmp)$').hasMatch(cleanUrl);
  }

  bool get isVideo {
    if (type.toLowerCase() == 'video') return true;
    final cleanUrl = content.split('?').first.toLowerCase();
    return RegExp(r'\.(mp4|webm|ogg|mov|m4v)$').hasMatch(cleanUrl);
  }

  bool get hasValidLocalFile =>
      localFilePath != null &&
      localFilePath!.isNotEmpty &&
      File(localFilePath!).existsSync();

  TappingAdModel copyWith({
    int? id,
    String? branchCode,
    String? content,
    int? duration,
    int? sequence,
    String? type,
    String? localFilePath,
  }) {
    return TappingAdModel(
      id: id ?? this.id,
      branchCode: branchCode ?? this.branchCode,
      content: content ?? this.content,
      duration: duration ?? this.duration,
      sequence: sequence ?? this.sequence,
      type: type ?? this.type,
      localFilePath: localFilePath ?? this.localFilePath,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'branch_code': branchCode,
        'content': content,
        'duration': duration,
        'sequence': sequence,
        'type': type,
        'local_file_path': localFilePath,
      };

  factory TappingAdModel.fromJson(Map<String, dynamic> json) {
    final rawDuration = json['duration'] is int
        ? json['duration'] as int
        : int.tryParse('${json['duration'] ?? 5}') ?? 5;
    return TappingAdModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id'] ?? 0}') ?? 0,
      branchCode: json['branch_code']?.toString() ?? '',
      content: json['content']?.toString().trim() ?? '',
      duration: rawDuration > 0 ? rawDuration : 5,
      sequence: json['sequence'] is int
          ? json['sequence'] as int
          : int.tryParse('${json['sequence'] ?? 0}') ?? 0,
      type: json['type']?.toString() ?? 'unknown',
      localFilePath: json['local_file_path']?.toString(),
    );
  }
}

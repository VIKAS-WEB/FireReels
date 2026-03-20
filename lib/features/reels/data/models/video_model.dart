class VideoModel {
  final String id;
  final String url;
  final String username;
  final String caption;
  final List<dynamic> likes; // IDs ki list

  VideoModel({
    required this.id,
    required this.url,
    required this.username,
    required this.caption,
    required this.likes,
  });

  // ✅ YE WALA FUNCTION ADD KARO: Firestore data ko Model mein badalne ke liye
  factory VideoModel.fromMap(Map<String, dynamic> map, String docId) {
    return VideoModel(
      id: docId,
      url: map['url'] ?? '',
      username: map['username'] ?? '',
      caption: map['caption'] ?? '',
      likes: map['likes'] is List ? map['likes'] : [],
    );
  }
}
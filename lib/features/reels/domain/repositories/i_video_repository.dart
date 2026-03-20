import 'package:fire_reels/features/reels/data/models/video_model.dart';

abstract class IVideoRepository {
  Stream<List<VideoModel>> getVideosStream();

  // ✅ Purana: Future<void> toggleLike(String videoId, int currentLikes);
  // ✅ Naya (Signature match karo):
  Future<void> toggleLike(String videoId, String userId, bool isCurrentlyLiked);
}
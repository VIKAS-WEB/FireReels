import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fire_reels/features/reels/data/models/video_model.dart';
import 'package:fire_reels/features/reels/domain/repositories/i_video_repository.dart';

class FirebaseVideoRepository implements IVideoRepository {
  final FirebaseFirestore _firestore;

  FirebaseVideoRepository(this._firestore);

  @override
  Stream<List<VideoModel>> getVideosStream() {
    return _firestore.collection('videos').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return VideoModel.fromMap(data, doc.id); // ✅ Updated fromMap use ho raha hai
      }).toList();
    });
  }

  // ✅ Updated: Ab ye userId aur like status ke sath kaam karta hai
  @override
  Future<void> toggleLike(String videoId, String userId, bool isCurrentlyLiked) async {
    final videoRef = _firestore.collection('videos').doc(videoId);

    if (isCurrentlyLiked) {
      // Agar pehle se liked tha, toh ID hatao
      await videoRef.update({
        'likes': FieldValue.arrayRemove([userId]),
      });
    } else {
      // Agar liked nahi tha, toh ID daalo
      await videoRef.update({
        'likes': FieldValue.arrayUnion([userId]),
      });
    }
  }
}
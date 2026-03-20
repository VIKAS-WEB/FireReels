import 'package:equatable/equatable.dart';
import 'package:fire_reels/features/reels/data/models/video_model.dart';

abstract class ReelsEvent extends Equatable {
  const ReelsEvent();

  @override
  List<Object> get props => [];
}

// App start hote hi data fetch karne ke liye
class FetchVideosEvent extends ReelsEvent {}

// Jab Firestore se naya data stream hoga
class VideosUpdatedEvent extends ReelsEvent {
  final List<VideoModel> videos;
  const VideosUpdatedEvent(this.videos);

  @override
  List<Object> get props => [videos];
}

// Jab user upar/niche scroll karega
class UpdateCurrentVideoIndexEvent extends ReelsEvent {
  final int index;
  const UpdateCurrentVideoIndexEvent(this.index);

  @override
  List<Object> get props => [index];
}

//For Video like button
class ToggleLikeEvent extends ReelsEvent {
  final String videoId;
  final bool isLiked; // ✅ Ye hona zaroori hai
  ToggleLikeEvent({required this.videoId, required this.isLiked});
}
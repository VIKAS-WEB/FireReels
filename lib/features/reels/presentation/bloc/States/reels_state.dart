import 'package:equatable/equatable.dart';
import 'package:fire_reels/features/reels/data/models/video_model.dart';

abstract class ReelsState extends Equatable {
  const ReelsState();
  
  @override
  List<Object> get props => [];
}

class ReelsInitial extends ReelsState {}

class ReelsLoading extends ReelsState {}

class ReelsLoaded extends ReelsState {
  final List<VideoModel> videos;
  final int currentIndex; // Memory management ke liye track karenge ki konsa video chal raha hai

  const ReelsLoaded({required this.videos, this.currentIndex = 0});

  // Equatable check karega ki agar data same hai toh bewajah screen refresh na kare
  @override
  List<Object> get props => [videos, currentIndex];
}

class ReelsError extends ReelsState {
  final String message;

  const ReelsError(this.message);

  @override
  List<Object> get props => [message];
}
import 'dart:async';
import 'package:fire_reels/features/reels/domain/repositories/i_video_repository.dart';
import 'package:fire_reels/features/reels/presentation/bloc/Events/reels_event.dart';
import 'package:fire_reels/features/reels/presentation/bloc/States/reels_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ✅ Auth zaroori hai userId ke liye

class ReelsBloc extends Bloc<ReelsEvent, ReelsState> {
  final IVideoRepository _repository;
  StreamSubscription? _videosSubscription;

  ReelsBloc(this._repository) : super(ReelsInitial()) {
    on<FetchVideosEvent>(_onFetchVideos);
    on<VideosUpdatedEvent>(_onVideosUpdated);
    on<UpdateCurrentVideoIndexEvent>(_onUpdateCurrentIndex);
    // ✅ 1. Is event ko register karna zaroori hai!
    on<ToggleLikeEvent>(_onToggleLike); 
  }

  void _onFetchVideos(FetchVideosEvent event, Emitter<ReelsState> emit) {
    emit(ReelsLoading());
    _videosSubscription?.cancel();
    
    _videosSubscription = _repository.getVideosStream().listen(
      (videos) {
        add(VideosUpdatedEvent(videos)); 
      },
      onError: (error) {
        emit(ReelsError(error.toString()));
      },
    );
  }

  void _onVideosUpdated(VideosUpdatedEvent event, Emitter<ReelsState> emit) {
    final currentIndex = state is ReelsLoaded ? (state as ReelsLoaded).currentIndex : 0;
    emit(ReelsLoaded(videos: event.videos, currentIndex: currentIndex));
  }

  void _onUpdateCurrentIndex(UpdateCurrentVideoIndexEvent event, Emitter<ReelsState> emit) {
    if (state is ReelsLoaded) {
      final currentState = state as ReelsLoaded;
      emit(ReelsLoaded(videos: currentState.videos, currentIndex: event.index));
    }
  }

  // ✅ 2. Updated Like Logic: Jo Repository ke naye rules ko maanta hai
  Future<void> _onToggleLike(ToggleLikeEvent event, Emitter<ReelsState> emit) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    try {
      // Repository ko teen cheezein chahiye: ID, UserID, aur current status
      await _repository.toggleLike(
        event.videoId, 
        currentUser.uid, 
        event.isLiked // ✅ Ensure karo aapke ToggleLikeEvent mein 'isLiked' bool hai
      ); 
    } catch (e) {
      print("Error liking video in Bloc: $e");
    }
  }

  @override
  Future<void> close() {
    _videosSubscription?.cancel();
    return super.close();
  }
}
import 'dart:ui';
import 'package:fire_reels/features/reels/presentation/bloc/Events/reels_event.dart';
import 'package:fire_reels/features/reels/presentation/bloc/States/reels_state.dart';
import 'package:fire_reels/features/reels/presentation/bloc/main/reels_bloc.dart';
import 'package:fire_reels/features/reels/presentation/widgets/videoPlayerItem.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReelsScreen extends StatelessWidget {
  final ValueNotifier<int> tabNotifier;
  const ReelsScreen({Key? key, required this.tabNotifier}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // LAYER 1: SCROLLABLE VIDEOS (Piche scroll hoga)
          BlocBuilder<ReelsBloc, ReelsState>(
            builder: (context, state) {
              if (state is ReelsLoading || state is ReelsInitial) {
                return const Center(child: CircularProgressIndicator(color: Colors.orangeAccent));
              } else if (state is ReelsError) {
                return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
              } else if (state is ReelsLoaded) {
                return PageView.builder(
                  scrollDirection: Axis.vertical,
                  itemCount: state.videos.length,
                  onPageChanged: (index) {
                    context.read<ReelsBloc>().add(UpdateCurrentVideoIndexEvent(index));
                  },
                  itemBuilder: (context, index) {
                    return VideoPlayerItem(
                      video: state.videos[index],
                      isPlaying: index == state.currentIndex,
                      tabNotifier: tabNotifier,
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),

          // LAYER 2: TOP ACTION ICONS (Back & Search)
          _buildTopActions(),

          // LAYER 3: STICKY BOTTOM NAV BAR (Screen par fix rahega)
          _buildStickyNavBar(),
        ],
      ),
    );
  }

  Widget _buildTopActions() {
    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _circleIcon(Icons.arrow_back_ios_new),
          _circleIcon(Icons.search),
        ],
      ),
    );
  }

  Widget _circleIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(color: Colors.black26, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _buildStickyNavBar() {
    return Positioned(
      bottom: 30,
      left: 20,
      right: 20,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 75,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                const Icon(Icons.home_filled, color: Colors.white, size: 28),
                // Login Screen Matching Gradient Button
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.orange, Colors.red, Colors.deepPurple],
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.local_fire_department, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text("Explore", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const Icon(Icons.card_giftcard, color: Colors.white70, size: 28),
                const Icon(Icons.person_outline, color: Colors.white70, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
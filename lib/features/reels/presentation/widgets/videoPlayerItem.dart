import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fire_reels/features/reels/data/models/video_model.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerItem extends StatefulWidget {
  final VideoModel video;
  final bool isPlaying;
  final ValueNotifier<int> tabNotifier;

  const VideoPlayerItem({
    Key? key, 
    required this.video, 
    required this.isPlaying,
    required this.tabNotifier,
  }) : super(key: key);

  @override
  _VideoPlayerItemState createState() => _VideoPlayerItemState();
}

class _VideoPlayerItemState extends State<VideoPlayerItem> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  
  // --- Naye State Variables ---
  bool _isLikedLocal = false; 
  int _likeCount = 0;
  bool _showBigHeart = false;
  bool _showTempIcon = false;
  IconData _centerIcon = Icons.play_arrow;

  @override
  void initState() {
    super.initState();
    _initController();
    
    // 1. Screen khulte hi check karo ki user ne pehle like kiya tha ya nahi
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      // NOTE: Ensure your VideoModel has 'likes' as a List<dynamic> or List<String>
      List<dynamic> currentLikes = widget.video.likes ?? [];
      _isLikedLocal = currentLikes.contains(currentUser.uid);
      _likeCount = currentLikes.length;
    }
    
    widget.tabNotifier.addListener(_onTabChanged);
  }

  void _initController() async {
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.video.url));
    await _controller.initialize();
    if (mounted) {
      setState(() {
        _isInitialized = true;
        _controller.setLooping(true);
        if (widget.isPlaying && widget.tabNotifier.value == 0) _controller.play();
      });
    }
  }

  void _onTabChanged() {
    if (!mounted || !_isInitialized) return;
    if (widget.tabNotifier.value != 0) {
      _controller.pause();
    } else if (widget.isPlaying) {
      _controller.play();
    }
  }

  @override
  void didUpdateWidget(covariant VideoPlayerItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isInitialized) {
      (widget.isPlaying && widget.tabNotifier.value == 0) ? _controller.play() : _controller.pause();
    }
  }

  @override
  void dispose() {
    widget.tabNotifier.removeListener(_onTabChanged);
    _controller.dispose();
    super.dispose();
  }

  // --- ACTIONS LOGIC ---

  void _togglePlay() async {
    _controller.value.isPlaying ? await _controller.pause() : await _controller.play();
    _triggerIconAnimation(_controller.value.isPlaying ? Icons.play_arrow : Icons.pause);
    setState(() {});
  }

  void _seek(bool forward) async {
    final target = _controller.value.position + Duration(seconds: forward ? 5 : -5);
    await _controller.seekTo(target);
    _triggerIconAnimation(forward ? Icons.forward_5 : Icons.replay_5);
  }

  void _triggerIconAnimation(IconData icon) {
    setState(() { _centerIcon = icon; _showTempIcon = true; });
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showTempIcon = false);
    });
  }

  // 1. FIREBASE SYNCED LIKE FUNCTION
  void _toggleLike() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return; 

    final String uid = currentUser.uid;
    // Apne collection ka naam ensure kar lena ('videos' ya 'reels')
    final videoRef = FirebaseFirestore.instance.collection('videos').doc(widget.video.id);

    // Optimistic UI Update (Turant reaction ke liye)
    setState(() {
      if (_isLikedLocal) {
        _isLikedLocal = false;
        _likeCount -= 1;
      } else {
        _isLikedLocal = true;
        _likeCount += 1;
        _showBigHeart = true;
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) setState(() => _showBigHeart = false);
        });
      }
    });

    // Background Firebase Update
    try {
      if (_isLikedLocal) {
        await videoRef.update({
          'likes': FieldValue.arrayUnion([uid])
        });
      } else {
        await videoRef.update({
          'likes': FieldValue.arrayRemove([uid])
        });
      }
    } catch (e) {
      print("Like update error: $e");
    }
  }

  // 2. SHARE FUNCTION
  void _shareVideo() {
    Share.share('Check out this awesome Fire Reel! 🔥\nWatch here: ${widget.video.url}');
  }

  // 3. UNAVAILABLE SNACKBAR
  void _showComingSoon() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar(); 
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Feature coming soon! 🚀', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Video Player Background
        GestureDetector(
          onTap: _togglePlay,
          onDoubleTapDown: (d) {
            if (d.globalPosition.dx < size.width * 0.3) _seek(false);
            else if (d.globalPosition.dx > size.width * 0.7) _seek(true);
            else { 
              if (!_isLikedLocal) _toggleLike(); // Double tap par like
            }
          },
          child: Container(
            color: Colors.black,
            child: _isInitialized 
                ? Center(child: AspectRatio(aspectRatio: _controller.value.aspectRatio, child: VideoPlayer(_controller)))
                : const Center(child: CircularProgressIndicator(color: Colors.orange)),
          ),
        ),

        _buildOverlay(),
        _buildSideBar(),
        _buildUserInfo(),

        if (_isInitialized)
          Positioned(
            bottom: 110, left: 0, right: 0,
            child: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, VideoPlayerValue value, child) {
                return SizedBox(
                  height: 2, width: size.width,
                  child: VideoProgressIndicator(
                    _controller, allowScrubbing: true,
                    colors: const VideoProgressColors(playedColor: Colors.orangeAccent, bufferedColor: Colors.white24, backgroundColor: Colors.white10),
                    padding: EdgeInsets.zero,
                  ),
                );
              },
            ),
          ),

        if (_showTempIcon) Center(child: _animatedIcon(_centerIcon)),
        if (_showBigHeart) Center(child: _animatedIcon(Icons.favorite, color: Colors.red)),
      ],
    );
  }

  Widget _animatedIcon(IconData icon, {Color color = Colors.white}) {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 400),
      tween: Tween<double>(begin: 0.5, end: 1.2),
      curve: Curves.elasticOut,
      builder: (c, double v, ch) => Transform.scale(scale: v, child: Icon(icon, color: color, size: 100)),
    );
  }

  Widget _buildOverlay() {
    return IgnorePointer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Colors.black45, Colors.transparent, Colors.black87], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
      ),
    );
  }

  Widget _buildSideBar() {
    return Positioned(
      right: 15, bottom: 230,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(30)),
            child: Column(children: [
              // 1. DYNAMIC LIKE BUTTON
              _iconItem(
                _isLikedLocal ? Icons.favorite : Icons.favorite_border, 
                "$_likeCount", // Yahan dynamically number dikhega
                _isLikedLocal ? Colors.red : Colors.white,
                _toggleLike
              ),
              const SizedBox(height: 25),
              
              // 2. COMMENTS BUTTON
              _iconItem(Icons.chat_bubble_outline, "163k", Colors.white, _showComingSoon),
              const SizedBox(height: 25),
              
              // 3. SHARE BUTTON
              _iconItem(Icons.send_outlined, "Share", Colors.white, _shareVideo),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _iconItem(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 28), 
          const SizedBox(height: 4), 
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 10))
        ]
      ),
    );
  }

  Widget _buildUserInfo() {
    return Positioned(
      left: 20, bottom: 135, right: 100,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          GestureDetector(
            onTap: _showComingSoon,
            child: const CircleAvatar(radius: 18, backgroundColor: Colors.orange, child: Icon(Icons.person, color: Colors.white, size: 18)),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _showComingSoon,
            child: Text(widget.video.username, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _showComingSoon,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.orange, Colors.red]), borderRadius: BorderRadius.circular(20)),
              child: const Text("Subscribe", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
        const SizedBox(height: 15),
        Text(widget.video.caption, style: const TextStyle(color: Colors.white, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
      ]),
    );
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fire_reels/features/reels/domain/repositories/firebase_video_repository.dart';
import 'package:fire_reels/features/reels/presentation/bloc/Events/reels_event.dart';
import 'package:fire_reels/features/reels/presentation/bloc/main/reels_bloc.dart';
import 'package:fire_reels/features/reels/presentation/bloc/Auth_bloc/main/auth_bloc.dart'; // Isko import karein
import 'package:fire_reels/features/reels/presentation/pages/LoginScreen.dart';
import 'package:fire_reels/features/reels/presentation/pages/MainNavigationScreen.dart';
import 'package:fire_reels/features/reels/presentation/pages/SplashScreen.dart';
import 'package:fire_reels/features/reels/presentation/pages/reels_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Status bar logic
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
    ),
  );
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 1. RepositoryProvider pehle ki tarah hi rahega
    return RepositoryProvider(
      create: (context) => FirebaseVideoRepository(FirebaseFirestore.instance),
      
      // 2. Ab yahan MultiBlocProvider ka use karenge taaki multiple Blocs provide kar sakein
      child: MultiBlocProvider(
        providers: [
          // Reels ke liye Bloc
          BlocProvider<ReelsBloc>(
            create: (context) => ReelsBloc(
              context.read<FirebaseVideoRepository>(),
            )..add(FetchVideosEvent()), 
          ),
          
          // Authentication ke liye Bloc (YE ADD KIYA HAI)
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(),
          ),
        ],
        child: MaterialApp(
          title: 'Fire Reels',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          // Splash screen se start karein taaki auth check ho sake
          home: const SplashScreen(), 
        ),
      ),
    );
  }
}
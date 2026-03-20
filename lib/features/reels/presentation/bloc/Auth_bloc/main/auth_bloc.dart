import 'package:fire_reels/features/reels/presentation/bloc/Auth_bloc/Events/auth_event.dart';
import 'package:fire_reels/features/reels/presentation/bloc/Auth_bloc/States/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  AuthBloc() : super(AuthInitial()) {
    
    // 1. Login Logic
    on<LoginRequestedEvent>((event, emit) async {
      emit(AuthLoading());
      try {
        UserCredential result = await _auth.signInWithEmailAndPassword(
          email: event.email,
          password: event.password,
        );
        emit(Authenticated(result.user!));
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });

    // 2. SignUp Logic
    on<SignUpRequestedEvent>((event, emit) async {
      emit(AuthLoading());
      try {
        UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: event.email,
          password: event.password,
        );
        // Display Name (Username) update karna
        await result.user?.updateDisplayName(event.username);
        emit(Authenticated(result.user!));
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });

    // 3. Logout Logic
    on<LogoutRequestedEvent>((event, emit) async {
      await _auth.signOut();
      emit(UnAuthenticated());
    });
  }
}
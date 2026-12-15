import 'package:equatable/equatable.dart';

abstract class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object?> get props => [];
}

class SplashInitial extends SplashState {}

class SplashLoading extends SplashState {}

class SplashCompleted extends SplashState {}

/// الحالة التي تُعرض عندما يكون التثبيت محظوراً على السيرفر.
class SplashBlocked extends SplashState {}

/// الحالة التي تُعرض عندما يتطلب التطبيق إدخال الاسم لأول مرة.
class SplashNameRequired extends SplashState {}

class SplashError extends SplashState {
  final String message;

  const SplashError(this.message);

  @override
  List<Object?> get props => [message];
}

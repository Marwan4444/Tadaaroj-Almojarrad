import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../services/database_service.dart';
import '../../../bare_print/data/services/pdf_generator_service.dart';
import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial());

  Future<void> initializeApp({Duration minDuration = const Duration(milliseconds: 2000)}) async {
    emit(SplashLoading());
    try {
      // Ensure database and PDF fonts/logo are copied and pre-cached in memory during splash screen
      await Future.wait([
        DatabaseService().database,
        PdfGeneratorService.preloadAssets(),
        Future.delayed(minDuration),
      ]);

      // Check local installation status
      final installation = await DatabaseService().getAppInstallation();

      if (installation != null && installation['status'] == 'blocked') {
        emit(SplashBlocked());
        return;
      }

      // If no display name saved yet, require name entry
      if (installation == null || installation['display_name'] == null || installation['display_name'].toString().isEmpty) {
        emit(SplashNameRequired());
        return;
      }

      emit(SplashCompleted());
    } catch (e) {
      emit(SplashCompleted());
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart'; // compute()
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../models/employee.dart';
import '../../../../models/calculation_models.dart';
import '../../../../services/calculation_engine.dart';
import '../../../../services/supabase_service.dart';
import '../../data/repositories/salary_repository.dart';
import 'salary_progression_state.dart';

// =============================================================================
// Top-level: بيانات تُمرَّر للـ Isolate (يجب أن تكون خارج الكلاس)
// =============================================================================

class _CalcArgs {
  final DateTime hireDate;
  final double initialBasic;
  final String? initialDegreeName;
  final DateTime? birthDate;
  final List<SpecialEvent> specialEvents;
  final int lastYear;

  const _CalcArgs({
    required this.hireDate,
    required this.initialBasic,
    this.initialDegreeName,
    this.birthDate,
    required this.specialEvents,
    required this.lastYear,
  });
}

/// دالة top-level — تعمل في Isolate منفصل بعيداً عن الـ UI Thread
CalculationResult _runCalculationInIsolate(_CalcArgs args) {
  const engine = SalaryCalculationEngine();
  return engine.calculate(
    hireDate: args.hireDate,
    initialBasic: args.initialBasic,
    initialDegreeName: args.initialDegreeName,
    birthDate: args.birthDate,
    specialEvents: args.specialEvents,
    lastYear: args.lastYear,
  );
}

// =============================================================================
// Cubit
// =============================================================================

class SalaryProgressionCubit extends Cubit<SalaryProgressionState> {
  final ISalaryRepository _repository;

  SalaryProgressionCubit({ISalaryRepository? repository})
    : _repository = repository ?? SalaryRepository(),
      super(const SalaryProgressionState());

  Future<void> loadInitialData() async {
    try {
      emit(state.copyWith(status: SalaryProgressionStatus.loading));
      final count = await _repository.getEmployeeCount();
      emit(
        state.copyWith(
          status: SalaryProgressionStatus.initial,
          totalEmployeesCount: count,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: SalaryProgressionStatus.error,
          errorMessage: 'فشل تحميل البيانات الأساسية: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> searchBySap(String sapText) async {
    final trimmed = sapText.trim();
    if (trimmed.isEmpty) return;

    final sapId = int.tryParse(trimmed);
    if (sapId == null) {
      emit(
        state.copyWith(
          status: SalaryProgressionStatus.error,
          errorMessage: 'رقم الساب غير صحيح، يرجى كتابة أرقام فقط',
        ),
      );
      return;
    }

    unawaited(SupabaseService.trackEvent('sap_search'));

    emit(
      state.copyWith(status: SalaryProgressionStatus.loading, clearError: true),
    );

    try {
      final emp = await _repository.getEmployeeBySap(sapId);
      if (emp == null) {
        emit(
          state.copyWith(
            status: SalaryProgressionStatus.error,
            clearEmployee: true,
            errorMessage: 'لا يوجد موظف مسجل برقم الساب ($sapId)',
          ),
        );
        return;
      }

      selectEmployee(emp);
    } catch (e) {
      emit(
        state.copyWith(
          status: SalaryProgressionStatus.error,
          errorMessage: 'خطأ أثناء البحث عن الموظف: ${e.toString()}',
        ),
      );
    }
  }

  void selectEmployee(Employee emp) {
    unawaited(SupabaseService.trackEvent('employee_selected'));
    emit(
      state.copyWith(
        employee: emp,
        specialEvents: [],
        lastYear: DateTime.now().year,
        clearError: true,
      ),
    );
    recalculate(); // fire & forget — Loading state يُصدَر داخل recalculate
  }

  void loadEmployeeProgression({
    required Employee employee,
    required double initialBasic,
    String? initialDegreeName,
    List<SpecialEvent>? specialEvents,
  }) {
    emit(
      state.copyWith(
        employee: employee,
        initialBasic: initialBasic,
        initialDegreeName: initialDegreeName,
        clearInitialDegreeName: initialDegreeName == null,
        specialEvents: specialEvents ?? [],
        lastYear: DateTime.now().year,
        clearError: true,
      ),
    );
    recalculate();
  }

  Future<void> searchEmployeesByName(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(searchResults: [], isSearchingByName: false));
      return;
    }

    unawaited(SupabaseService.trackNameSearch());

    emit(state.copyWith(isSearchingByName: true));
    try {
      final results = await _repository.searchEmployeesByName(
        trimmed,
        limit: 30,
      );
      emit(state.copyWith(searchResults: results, isSearchingByName: false));
    } catch (e) {
      emit(
        state.copyWith(
          searchResults: [],
          isSearchingByName: false,
          errorMessage: 'خطأ أثناء البحث بالاسم',
        ),
      );
    }
  }

  void clearSearchResults() {
    emit(state.copyWith(searchResults: [], isSearchingByName: false));
  }

  void updateInitialBasic(double basic) {
    emit(state.copyWith(initialBasic: basic));
    recalculate();
  }

  void updateInitialDegree(String degreeName) {
    emit(state.copyWith(initialDegreeName: degreeName));
    recalculate();
  }

  void updateInitialBasicAndDegree(double basic, String degreeName) {
    emit(state.copyWith(initialBasic: basic, initialDegreeName: degreeName));
    recalculate();
  }

  void updateLastYear(int year) {
    final hireDate = state.employee?.parsedHireDate;
    final minimumYear = hireDate?.year ?? 2000;
    final maximumYear = DateTime.now().year + 10;
    if (state.employee == null ||
        year < minimumYear ||
        year > maximumYear ||
        year == state.effectiveLastYear) {
      return;
    }

    emit(state.copyWith(lastYear: year));
    recalculate();
  }

  Future<void> updateHireDate(
    String newHireDate, {
    bool persistInDatabase = true,
  }) async {
    if (state.employee == null) return;
    final updatedEmployee = state.employee!.copyWith(hireDate: newHireDate);
    final minimumYear = updatedEmployee.parsedHireDate?.year ?? 2000;
    final maximumYear = DateTime.now().year + 10;
    final adjustedLastYear = state.effectiveLastYear < minimumYear
        ? minimumYear
        : (state.effectiveLastYear > maximumYear
              ? maximumYear
              : state.effectiveLastYear);
    emit(state.copyWith(employee: updatedEmployee, lastYear: adjustedLastYear));

    if (persistInDatabase) {
      try {
        await _repository.updateEmployeeHireDate(
          state.employee!.sapId,
          newHireDate,
        );
      } catch (_) {}
    }

    await recalculate();
  }

  void addSpecialEvent(SpecialEvent event) {
    final updatedList = List<SpecialEvent>.from(state.specialEvents)
      ..add(event);
    emit(state.copyWith(specialEvents: updatedList));
    recalculate();
  }

  void updateSpecialEvent(int index, SpecialEvent updatedEvent) {
    if (index < 0 || index >= state.specialEvents.length) return;
    final updatedList = List<SpecialEvent>.from(state.specialEvents);
    updatedList[index] = updatedEvent;
    emit(state.copyWith(specialEvents: updatedList));
    recalculate();
  }

  void removeSpecialEvent(int index) {
    if (index < 0 || index >= state.specialEvents.length) return;
    final updatedList = List<SpecialEvent>.from(state.specialEvents)
      ..removeAt(index);
    emit(state.copyWith(specialEvents: updatedList));
    recalculate();
  }

  void clearSpecialEvents() {
    emit(state.copyWith(specialEvents: []));
    recalculate();
  }

  /// ═══════════════════════════════════════════════════════════════════
  /// الحساب الرئيسي — يعمل في Background Isolate منفصل عن الـ UI Thread
  /// بهذا الشكل لا يحدث أي تجميد للشاشة حتى على الأجهزة الضعيفة
  /// ═══════════════════════════════════════════════════════════════════
  Future<void> recalculate() async {
    if (state.employee == null) return;

    // إصدار حالة loading لإظهار الـ Skeleton
    emit(
      state.copyWith(status: SalaryProgressionStatus.loading, clearError: true),
    );

    try {
      final employee = state.employee!;

      // استخراج تواريخ الموظف المحللة
      final hireDate = employee.parsedHireDate ?? DateTime(2000, 1, 1);
      final birthDate = employee.parsedBirthDate;

      // نهاية التدرج قابلة للاختيار؛ القيمة الافتراضية هي السنة الحالية.
      final lastYear = state.effectiveLastYear;

      // ═══════════════════════════════════════════
      // الحساب الثقيل يعمل في Background Isolate
      // ═══════════════════════════════════════════
      final result = await compute<_CalcArgs, CalculationResult>(
        _runCalculationInIsolate,
        _CalcArgs(
          hireDate: hireDate,
          initialBasic: state.initialBasic,
          initialDegreeName: state.initialDegreeName,
          birthDate: birthDate,
          specialEvents: state.specialEvents,
          lastYear: lastYear,
        ),
      );

      // التحقق من أن الـ Cubit لم يُغلق قبل إصدار النتيجة
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SalaryProgressionStatus.loaded,
            calculationResult: result,
            clearError: true,
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SalaryProgressionStatus.error,
            errorMessage: 'خطأ أثناء احتساب الأساسي المجرد: ${e.toString()}',
          ),
        );
      }
    }
  }
}

import 'package:equatable/equatable.dart';
import '../../../../models/employee.dart';
import '../../../../models/calculation_models.dart';
import '../../../../services/calculation_engine.dart';

enum SalaryProgressionStatus { initial, loading, loaded, error }

class SalaryProgressionState extends Equatable {
  final SalaryProgressionStatus status;
  final Employee? employee;
  final CalculationResult? calculationResult;
  final List<SpecialEvent> specialEvents;
  final double initialBasic;
  final String? initialDegreeName;
  final int totalEmployeesCount;
  final String? errorMessage;
  final List<Employee> searchResults;
  final bool isSearchingByName;

  /// Null means the calculation follows the current calendar year.
  final int? lastYear;

  int get effectiveLastYear => lastYear ?? DateTime.now().year;

  const SalaryProgressionState({
    this.status = SalaryProgressionStatus.initial,
    this.employee,
    this.calculationResult,
    this.specialEvents = const [],
    this.initialBasic = 40.0,
    this.initialDegreeName,
    this.totalEmployeesCount = 0,
    this.errorMessage,
    this.searchResults = const [],
    this.isSearchingByName = false,
    this.lastYear,
  });

  SalaryProgressionState copyWith({
    SalaryProgressionStatus? status,
    Employee? employee,
    CalculationResult? calculationResult,
    bool clearEmployee = false,
    List<SpecialEvent>? specialEvents,
    double? initialBasic,
    String? initialDegreeName,
    bool clearInitialDegreeName = false,
    int? totalEmployeesCount,
    String? errorMessage,
    bool clearError = false,
    List<Employee>? searchResults,
    bool? isSearchingByName,
    int? lastYear,
  }) {
    return SalaryProgressionState(
      status: status ?? this.status,
      employee: clearEmployee ? null : (employee ?? this.employee),
      calculationResult: clearEmployee
          ? null
          : (calculationResult ?? this.calculationResult),
      specialEvents: specialEvents ?? this.specialEvents,
      initialBasic: initialBasic ?? this.initialBasic,
      initialDegreeName: clearInitialDegreeName
          ? null
          : (initialDegreeName ?? this.initialDegreeName),
      totalEmployeesCount: totalEmployeesCount ?? this.totalEmployeesCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchResults: searchResults ?? this.searchResults,
      isSearchingByName: isSearchingByName ?? this.isSearchingByName,
      lastYear: lastYear ?? this.lastYear,
    );
  }

  @override
  List<Object?> get props => [
    status,
    employee,
    calculationResult,
    specialEvents,
    initialBasic,
    initialDegreeName,
    totalEmployeesCount,
    errorMessage,
    searchResults,
    isSearchingByName,
    lastYear,
  ];
}

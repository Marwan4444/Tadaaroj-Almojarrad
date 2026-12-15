import '../../../../models/employee.dart';
import '../../../../services/database_service.dart';

abstract class ISalaryRepository {
  Future<Employee?> getEmployeeBySap(int sapId);
  Future<List<Employee>> searchEmployeesByName(String query, {int limit = 20});
  Future<int> getEmployeeCount();
  Future<void> updateEmployeeHireDate(int sapId, String newHireDate);
}

class SalaryRepository implements ISalaryRepository {
  final DatabaseService _dbService;

  SalaryRepository({DatabaseService? dbService})
      : _dbService = dbService ?? DatabaseService();

  @override
  Future<Employee?> getEmployeeBySap(int sapId) =>
      _dbService.getEmployeeBySap(sapId);

  @override
  Future<List<Employee>> searchEmployeesByName(String query, {int limit = 20}) =>
      _dbService.searchEmployeesByName(query, limit: limit);

  @override
  Future<int> getEmployeeCount() => _dbService.getEmployeeCount();

  @override
  Future<void> updateEmployeeHireDate(int sapId, String newHireDate) =>
      _dbService.updateEmployeeHireDate(sapId, newHireDate);
}

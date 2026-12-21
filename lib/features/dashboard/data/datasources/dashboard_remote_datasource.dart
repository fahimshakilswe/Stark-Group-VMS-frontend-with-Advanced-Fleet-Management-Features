import 'package:dio/dio.dart';
import 'package:stark_vms_frontend/core/network/dio_client.dart';
import 'package:stark_vms_frontend/features/dashboard/data/datasources/dashboard_api_service.dart';
import 'package:stark_vms_frontend/features/dashboard/data/models/dashboard_summary_model.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardSummaryModel> getSummary();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final DashboardApiService _apiService;

  DashboardRemoteDataSourceImpl(this._apiService);

  @override
  Future<DashboardSummaryModel> getSummary() async {
    try {
      final response = await _apiService.getSummary();
      if (response.data == null) {
        throw Exception(response.message ?? 'Dashboard summary response is empty');
      }
      return response.data!;
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}

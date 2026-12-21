import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:stark_vms_frontend/core/constants/api_constants.dart';
import 'package:stark_vms_frontend/features/dashboard/data/models/dashboard_summary_api_response.dart';

part 'dashboard_api_service.g.dart';

@RestApi()
abstract class DashboardApiService {
  factory DashboardApiService(Dio dio, {String baseUrl}) = _DashboardApiService;

  @GET(ApiConstants.dashboardSummary)
  Future<DashboardSummaryApiResponse> getSummary();
}

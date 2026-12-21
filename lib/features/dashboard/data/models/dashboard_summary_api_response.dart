import 'package:json_annotation/json_annotation.dart';
import 'package:stark_vms_frontend/features/dashboard/data/models/dashboard_summary_model.dart';

part 'dashboard_summary_api_response.g.dart';

@JsonSerializable()
class DashboardSummaryApiResponse {
  final bool success;
  final String? message;
  final DashboardSummaryModel? data;
  final String? timestamp;

  const DashboardSummaryApiResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory DashboardSummaryApiResponse.fromJson(Map<String, dynamic> json) =>
      _$DashboardSummaryApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardSummaryApiResponseToJson(this);
}

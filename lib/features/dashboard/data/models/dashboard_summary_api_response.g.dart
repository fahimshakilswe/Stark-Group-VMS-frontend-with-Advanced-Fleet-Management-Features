// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_summary_api_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DashboardSummaryApiResponse _$DashboardSummaryApiResponseFromJson(
  Map<String, dynamic> json,
) => DashboardSummaryApiResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : DashboardSummaryModel.fromJson(json['data'] as Map<String, dynamic>),
  timestamp: json['timestamp'] as String?,
);

Map<String, dynamic> _$DashboardSummaryApiResponseToJson(
  DashboardSummaryApiResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'timestamp': instance.timestamp,
};

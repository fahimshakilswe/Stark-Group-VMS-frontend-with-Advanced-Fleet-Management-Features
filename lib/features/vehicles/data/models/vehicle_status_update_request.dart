import 'package:json_annotation/json_annotation.dart';

part 'vehicle_status_update_request.g.dart';

@JsonSerializable()
class VehicleStatusUpdateRequest {
  final String status;

  const VehicleStatusUpdateRequest({required this.status});

  factory VehicleStatusUpdateRequest.fromJson(Map<String, dynamic> json) =>
      _$VehicleStatusUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleStatusUpdateRequestToJson(this);
}

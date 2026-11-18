import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/dashboard/data/models/dashboard_dto.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardDto> getDashboard();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  const DashboardRemoteDataSourceImpl({required this.client});

  final ApiClient client;

  @override
  Future<DashboardDto> getDashboard() async {
    final response = await client.send(
      (dio) => dio.get(ApiEndpoints.dashboard),
    );

    final rawData = response.data;
    Map<String, dynamic> dataMap;
    if (rawData is Map<String, dynamic> &&
        rawData['data'] is Map<String, dynamic>) {
      dataMap = rawData['data'] as Map<String, dynamic>;
    } else if (rawData is Map<String, dynamic>) {
      dataMap = rawData;
    } else {
      dataMap = <String, dynamic>{};
    }

    return DashboardDto.fromJson(dataMap);
  }
}

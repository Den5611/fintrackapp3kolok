import 'package:dio/dio.dart';
import 'package:fin_tracker/services/dio_client.dart';

class DollarApiService {
  final Dio _dio = DioClient.getDio();

  Future<double> getDollarCourse() async {
    final response = await _dio.get(
      '/api/v1/average',
      options: Options(
        headers: {
          'Authorization':
              'Bearer nQpMrDZmuGgGMFjd2kjfzl3m2VY1geRPzaWZHaIh968021b8',
        },
      ),
    );

    final rawValue = response.data['buy_usd'] ?? response.data['average_buy'];
    if (rawValue == null) {
      throw Exception('USD key not found in response');
    }

    return double.tryParse(rawValue.toString()) ?? 0.0;
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

import '../../../core/config/app_config.dart';
import '../../models/target_destination_model.dart';

@lazySingleton
class AttractionRemoteDataSource {
  const AttractionRemoteDataSource(this._client);

  final http.Client _client;

  Future<TargetDestinationModel> fetchNearestDestination() async {
    final response = await _client.get(
      Uri.parse(AppConfig.nearestAttractionUrl),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch destination coordinates '
        '[${response.statusCode}]: ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return TargetDestinationModel.fromJson(body);
  }
}

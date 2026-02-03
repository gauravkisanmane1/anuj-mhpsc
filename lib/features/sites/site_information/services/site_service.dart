import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mhpsc/core/utils/urls.dart';
import '../../../../core/utils/token_manager.dart';
import '../models/site_model.dart';

class SiteService {
  Future<List<SiteModel>> fetchAllProjects() async {
    final fetchedUserId = await TokenManager.getId();

    var headers = {
      'accept': 'application/json',
      'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
    };

    try {
      String apiUrl = '${BaseUrls.getProjects}?auth_id=$fetchedUserId';
      var request = http.Request('GET', Uri.parse(apiUrl));
      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String body = await response.stream.bytesToString();
        final data = json.decode(body);
        List<SiteModel> sites = [];

        if (data['data'] != null && data['data']['Project'] != null) {
          for (var project in data['data']['Project']) {
            sites.add(SiteModel.fromJson(project));
          }
        }
        return sites;
      } else {
        return [];
      }
    } catch (e) {
      print('Fetch all projects exception: $e');
      return [];
    }
  }
}

import 'dart:convert';
import 'package:eventhub/models/eventModel.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ExploreController extends GetxController {
  final events = <Eventmodel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchEvents();
  }

  Future<void> fetchEvents() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final url = Uri.parse(
        'https://arguably-kindle-acetone.ngrok-free.dev/api/v1/events',
      );

      final response = await http
          .get(url, headers: {'ngrok-skip-browser-warning': 'true'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Events API returned ${response.statusCode}');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'];

      if (body['success'] != true || data is! List) {
        throw const FormatException('Unexpected events response');
      }

      final loadedEvents = data.map((item) {
        return Eventmodel.fromJson(item as Map<String, dynamic>);
      }).toList();

      events.assignAll(loadedEvents);
    } catch (error) {
      errorMessage.value = 'Unable to load events $error';
    } finally {
      isLoading.value = false;
    }
  }
}

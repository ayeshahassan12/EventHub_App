import 'dart:convert';
import 'package:eventhub/constants/api_constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class CategoryController extends GetxController {
  final categories = <Map<String, String>>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getCategories();
  }

  Future<void> getCategories() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await http
          .get(
            Uri.parse(ApiConstants.categories),
            headers: {
              'Accept': 'application/json',
              'ngrok-skip-browser-warning': 'true',
            },
          )
          .timeout(const Duration(seconds: 15));
      final body = jsonDecode(response.body);
      if (response.statusCode != 200 ||
          body['success'] != true ||
          body['data'] is! List) {
        errorMessage.value = 'Could not load categories.';
      } else {
        final loaded = <Map<String, String>>[];
        for (final row in body['data']) {
          final name = row['name'];
          final id = row['id'];
          if (id is String &&
              id.isNotEmpty &&
              name is String &&
              name.trim().isNotEmpty) {
            loaded.add({'id': id, 'name': name.trim()});
          }
        }
        categories.assignAll(loaded);
        if (loaded.isEmpty)
          errorMessage.value = 'No Tech Event or Workshops category found.';
      }
    } catch (_) {
      errorMessage.value = 'Could not load categories. Please retry.';
    } finally {
      isLoading.value = false;
    }
    if (errorMessage.value.isNotEmpty)
      Get.snackbar('Categories', errorMessage.value);
  }
}

import 'dart:convert';
import 'package:eventhub/constants/api_constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Eventmodel {
  final String? id, imageUrl;
  final String event, category, venue, description, currency, status;
  final int totalTickets;
  final double ticketPrice;
  final bool hasPrice, hasCapacity;
  final DateTime? startsAt;
  final int? availableQuantity;

  const Eventmodel({
    this.id, required this.event, required this.category, required this.venue,
    required this.description, required this.totalTickets, required this.ticketPrice,
    this.hasPrice = true, this.hasCapacity = true, this.currency = 'PKR',
    this.imageUrl, this.startsAt, this.availableQuantity, this.status = '',
  });

  factory Eventmodel.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    double? price = double.tryParse('${json['startingPrice']}');
    int? capacity = int.tryParse('${json['totalCapacity']}');
    final types = json['ticketTypes'];
    if (types is List && types.isNotEmpty) {
      double? lowest;
      int total = 0;
      bool complete = true;
      for (final type in types.whereType<Map>()) {
        final amount = double.tryParse('${type['price']}');
        if (amount != null && (lowest == null || amount < lowest)) lowest = amount;
        final count = int.tryParse('${type['capacity']}');
        if (count == null) complete = false;
        total += count ?? 0;
      }
      price ??= lowest;
      if (complete) capacity ??= total;
    }
    return Eventmodel(
      id: json['id'], event: json['title'], description: json['description'] ?? '',
      category: category is Map ? category['name'] ?? '' : '',
      venue: [json['venueName'], json['city']].whereType<String>()
          .where((part) => part.isNotEmpty).join(', '),
      ticketPrice: price ?? 0, hasPrice: price != null,
      totalTickets: capacity ?? 0, hasCapacity: capacity != null,
      startsAt: DateTime.tryParse('${json['startsAt']}'),
      availableQuantity: int.tryParse('${json['availableQuantity']}'),
      currency: json['currency'] ?? 'PKR', imageUrl: json['imageUrl'],
      status: json['status'] ?? '',
    );
  }

  String get displayPrice {
    if (!hasPrice) return 'Price unavailable';
    final prefix = currency == 'PKR' ? 'Rs.' : currency;
    return '$prefix ${ticketPrice.toStringAsFixed(2)}';
  }
}

class MyEventController extends GetxController {
  final events = <Eventmodel>[].obs;
  final loading = false.obs;
  final saving = false.obs;

  @override
  void onInit() {
    super.onInit();
    getEvents();
  }

  void addEvents(Eventmodel event) {
    events.insert(0, event);
    update();
  }

  Future<Map<String, String>?> headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      Get.snackbar('Login required', 'Please sign in again.');
      return null;
    }
    return {
      'Authorization': 'Bearer $token', 'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
  }

  Future<void> getEvents() async {
    if (loading.value) return;
    loading.value = true;
    try {
      final auth = await headers();
      if (auth == null) return;
      final loaded = <Eventmodel>[];
      int page = 1;
      while (true) {
        final url = Uri.parse(ApiConstants.organizerEventsList).replace(
          queryParameters: {'page': '$page', 'limit': '20'},
        );
        final response = await http.get(url, headers: auth).timeout(const Duration(seconds: 15));
        final body = jsonDecode(response.body);
        if (response.statusCode != 200 || body['success'] != true) {
          Get.snackbar('My Events', body['error']?['message'] ?? 'Could not load events.');
          return;
        }
        final rows = body['data'] as List;
        loaded.addAll(rows.map((row) => Eventmodel.fromJson(row)));
        if (rows.length < 20) break;
        page++;
      }
      events.assignAll(loaded);
      update();
    } catch (_) {
      Get.snackbar('My Events', 'Could not load events. Check your connection and retry.');
    } finally {
      loading.value = false;
    }
  }

  Future<bool> submit(String url, {Map<String, dynamic>? data}) async {
    if (saving.value) return false;
    saving.value = true;
    try {
      final auth = await headers();
      if (auth == null) return false;
      final response = await http.post(Uri.parse(url), headers: auth,
          body: data == null ? null : jsonEncode(data)).timeout(const Duration(seconds: 15));
      final result = jsonDecode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300 || result['success'] != true) {
        Get.snackbar('Event', result['error']?['message'] ?? 'Request failed.');
        return false;
      }
      return true;
    } catch (_) {
      Get.snackbar('Event', 'Could not confirm the result. Refresh My Events before retrying.');
      return false;
    } finally {
      saving.value = false;
    }
  }
}

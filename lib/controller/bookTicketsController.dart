import 'dart:async';
import 'dart:convert';

import 'package:eventhub/constants/api_constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class TicketOption {
  final String id;
  final String name;
  final int priceMinor;
  final int available;

  const TicketOption(this.id, this.name, this.priceMinor, this.available);

  factory TicketOption.fromJson(Map<String, dynamic> json) {
    final priceText = json['price'].toString();

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(priceText)) {
      throw const FormatException('Invalid ticket price');
    }

    final parts = priceText.split('.');
    final fraction = parts.length == 2 ? parts.last.padRight(2, '0') : '00';

    return TicketOption(
      json['id'] as String,
      json['name'] as String,
      int.parse(parts.first) * 100 + int.parse(fraction),
      json['isActive'] == true ? json['availableQuantity'] as int : 0,
    );
  }
}

class Bookticketscontroller extends GetxController {
  final types = <TicketOption>[].obs;
  final quantities = <String, int>{}.obs;
  final loading = false.obs;
  final error = ''.obs;

  int quantity(TicketOption type) => quantities[type.id] ?? 0;

  int get totalMinor => types.fold<int>(
        0,
        (sum, type) => sum + type.priceMinor * quantity(type),
      );

  void change(TicketOption type, int delta) {
    final next = quantity(type) + delta;
    final selectedCount = quantities.values.fold<int>(0, (a, b) => a + b);

    if (delta > 0 && selectedCount >= 20) {
      Get.snackbar('Ticket limit', 'Select up to 20 tickets per booking.');
      return;
    }

    if (delta > 0 && quantity(type) == 0 && quantities.length >= 2) {
      Get.snackbar('Ticket limit', 'Select up to two ticket types per booking.');
      return;
    }

    if (next < 0 || next > type.available) return;

    if (next == 0) {
      quantities.remove(type.id);
    } else {
      quantities[type.id] = next;
    }
  }

  Future<void> load(String? eventId) async {
    if (loading.value) return;

    if (eventId == null || eventId.isEmpty) {
      error.value = 'Ticket availability requires a published event.';
      return;
    }

    loading.value = true;
    error.value = '';
    quantities.clear();
    types.clear();

    try {
      final path =
          '${ApiConstants.eventDetails(Uri.encodeComponent(eventId))}/ticket-types';

      final response = await http.get(
        Uri.parse(path),
        headers: {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        error.value = 'Could not load tickets (${response.statusCode}).';
        return;
      }

      final result = jsonDecode(response.body);

      if (result is! Map ||
          result['success'] != true ||
          result['data'] is! List) {
        throw const FormatException('Invalid ticket list');
      }

      final options = (result['data'] as List)
          .map((row) => TicketOption.fromJson(row as Map<String, dynamic>))
          .toList();

      types.assignAll(options);
    } on TimeoutException {
      error.value = 'Request timed out. Please try again.';
    } on http.ClientException {
      error.value = 'Check your backend and ngrok connection.';
    } catch (_) {
      error.value = 'Could not read ticket details.';
    } finally {
      loading.value = false;
    }
  }
}
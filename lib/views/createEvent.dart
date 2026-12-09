import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/controller/categoryController.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:eventhub/widgets/page_content.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class Createevent extends StatefulWidget {
  const Createevent({super.key});

  @override
  State<Createevent> createState() => _CreateeventState();
}

class _CreateeventState extends State<Createevent> {
  final eventController = TextEditingController();
  final descriptionController = TextEditingController();
  final venueController = TextEditingController();
  final ticketController = TextEditingController();
  final amountController = TextEditingController();
  final dateTimeController = TextEditingController();

  final categoryController = Get.put(CategoryController());
  final organizer = Get.find<MyEventController>();

  final descriptionFocus = FocusNode();
  final ticketFocus = FocusNode();
  final amountFocus = FocusNode();

  String? selectedCategoryId;
  DateTime? selectedDateTime;

  @override
  void dispose() {
    eventController.dispose();
    descriptionController.dispose();
    venueController.dispose();
    ticketController.dispose();
    amountController.dispose();
    dateTimeController.dispose();
    descriptionFocus.dispose();
    ticketFocus.dispose();
    amountFocus.dispose();
    super.dispose();
  }

  Future<void> selectDateTime() async {
    FocusScope.of(context).unfocus();

    // Use Pakistan time even if the device is in another timezone.
    final pakistanNow = DateTime.now().toUtc().add(const Duration(hours: 5));
    final initialDateTime = selectedDateTime ?? pakistanNow;

    final date = await showDatePicker(
      context: context,
      initialDate: initialDateTime,
      firstDate: DateTime(1910),
      lastDate: DateTime(3000),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: initialDateTime.hour,
        minute: initialDateTime.minute,
      ),
    );

    if (time == null || !mounted) return;

    // Keep the selected PKT date and clock time together.
    selectedDateTime = DateTime.utc(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    final dateLabel = MaterialLocalizations.of(context).formatCompactDate(date);
    dateTimeController.text = '$dateLabel · ${time.format(context)}';
  }

  Future<void> saveEvent() async {
    if (organizer.saving.value) return;

    final title = eventController.text.trim();
    final venue = venueController.text.trim();
    final description = descriptionController.text.trim();
    final categoryId = selectedCategoryId;

    if (title.isEmpty ||
        venue.isEmpty ||
        description.isEmpty ||
        categoryId == null) {
      Get.snackbar(
        'Event details',
        'Enter the event name, venue and description, and select a category.',
      );
      return;
    }

    final dateTime = selectedDateTime;
    if (dateTime == null) {
      Get.snackbar('Schedule', 'Select the event date and time.');
      return;
    }

    final startsAt = dateTime.subtract(const Duration(hours: 5));
    if (!startsAt.isAfter(DateTime.now())) {
      Get.snackbar('Schedule', 'Choose a future date and time.');
      return;
    }

    final price = double.tryParse(amountController.text.trim());
    final capacity = int.tryParse(ticketController.text.trim());

    if (price == null ||
        !price.isFinite ||
        price < 0.01 ||
        capacity == null ||
        capacity < 1) {
      Get.snackbar(
        'Ticket details',
        'Enter a positive price and quantity for general tickets.',
      );
      return;
    }

    final ok = await organizer.submit(
      ApiConstants.creatingDraft,
      data: {
        'title': title,
        'description': description,
        'categoryId': categoryId,
        'venueName': venue,
        'startsAt': startsAt.toIso8601String(),
        'timezone': 'Asia/Karachi',
        'currency': 'PKR',
        'ticketTypes': [
          {
            'name': 'General',
            'price': price.toStringAsFixed(2),
            'capacity': capacity,
          },
        ],
      },
    );

    if (ok && mounted) Navigator.pop(context, true);
  }

  InputDecoration fieldDecoration({
    String? hint,
    IconData? icon,
    double radius = 14,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: theme.dividerColor),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: theme.textTheme.bodySmall?.color),
      filled: true,
      fillColor: colors.surface,
      suffixIcon: icon == null ? null : Icon(icon, color: colors.primary),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: colors.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mutedText = theme.textTheme.bodySmall?.color;
    final fieldStyle = TextStyle(color: colors.onSurface);

    final labelStyle = GoogleFonts.dmSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const SectionTitle(
                'Create event',
                description:
                    'Set the location, schedule and ticket details for your draft.',
              ),
              const SizedBox(height: 20),

              Text('Event', style: labelStyle),
              const SizedBox(height: 10),
              TextField(
                controller: eventController,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
                style: fieldStyle,
                decoration: fieldDecoration(
                  hint: 'e.g Future Tech Summit 2026',
                ),
              ),
              const SizedBox(height: 15),

              Text('Category', style: labelStyle),
              const SizedBox(height: 10),
              Obx(() {
                if (categoryController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                final categories = categoryController.categories;
                if (categories.isEmpty) {
                  return TextButton(
                    onPressed: categoryController.getCategories,
                    child: const Text('Reload categories'),
                  );
                }

                return DropdownButtonFormField<String>(
                  initialValue: selectedCategoryId,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(15),
                  dropdownColor: colors.surface,
                  style: fieldStyle,
                  hint: Text(
                    'Select Category',
                    style: TextStyle(color: mutedText),
                  ),
                  decoration: fieldDecoration(),
                  items: categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category['id']!,
                      child: Text(category['name']!),
                    );
                  }).toList(),
                  onChanged: (id) {
                    setState(() => selectedCategoryId = id);
                  },
                );
              }),
              const SizedBox(height: 15),

              Text('Event date & time (PKT)', style: labelStyle),
              const SizedBox(height: 8),
              TextField(
                controller: dateTimeController,
                readOnly: true,
                style: fieldStyle,
                onTap: selectDateTime,
                decoration: fieldDecoration(
                  hint: 'Select date and time',
                  icon: Icons.calendar_month,
                  radius: 30,
                ),
              ),
              const SizedBox(height: 15),

              Text('Venue', style: labelStyle),
              const SizedBox(height: 10),
              TextField(
                controller: venueController,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => descriptionFocus.requestFocus(),
                style: fieldStyle,
                decoration: fieldDecoration(hint: 'e.g Expo Hall A'),
              ),
              const SizedBox(height: 15),

              Text('Description', style: labelStyle),
              const SizedBox(height: 10),
              TextField(
                controller: descriptionController,
                focusNode: descriptionFocus,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => ticketFocus.requestFocus(),
                minLines: 2,
                maxLines: 6,
                style: fieldStyle,
                decoration: fieldDecoration(hint: 'Enter Description'),
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Text('General tickets', style: labelStyle),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: ticketController,
                      focusNode: ticketFocus,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => amountFocus.requestFocus(),
                      keyboardType: TextInputType.number,
                      style: fieldStyle,
                      decoration: fieldDecoration(hint: '100'),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Text('Amount', style: labelStyle),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: amountController,
                      focusNode: amountFocus,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => FocusScope.of(context).unfocus(),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: fieldStyle,
                      decoration: fieldDecoration(hint: 'Rs 2500'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.surface,
                      foregroundColor: colors.onSurface,
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: organizer.saving.value ? null : saveEvent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                      ),
                      child: Text(
                        organizer.saving.value ? 'Saving...' : 'Save draft',
                        style: TextStyle(color: colors.onPrimary),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
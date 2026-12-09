import 'package:eventhub/constants/images.dart';
import 'package:eventhub/models/eventModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

enum _EventAction { edit, delete }

const _pakistanOffset = Duration(hours: 5);

class Organizerseventscreen extends StatefulWidget {
  const Organizerseventscreen({super.key});

  @override
  State<Organizerseventscreen> createState() =>
      _OrganizerseventscreenState();
}

class _OrganizerseventscreenState extends State<Organizerseventscreen> {
  final List<Eventmodel> events = [];

  Future<void> openEventForm({Eventmodel? event}) async {
    final savedEvent = await showModalBottomSheet<Eventmodel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (_) => _EventForm(event: event),
    );

    if (!mounted || savedEvent == null) return;

    setState(() {
      if (event == null) {
        events.insert(0, savedEvent);
      } else {
        final index = events.indexOf(event);
        if (index != -1) events[index] = savedEvent;
      }
    });
  }

  Future<void> deleteEvent(Eventmodel event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text('Remove "${event.event}" from My Events?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      events.remove(event);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mutedText = theme.textTheme.bodySmall?.color;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Events'),
        centerTitle: true,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      body: events.isEmpty
          ? const Center(child: Text('No events found'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                final dateTime = event.startsAt?.toUtc().add(_pakistanOffset);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          Images.eventImage,
                          width: 76,
                          height: 90,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.event,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(event.venue),
                            if (dateTime != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                '${MaterialLocalizations.of(context).formatCompactDate(dateTime)}'
                                ' · ${TimeOfDay.fromDateTime(dateTime).format(context)} PKT',
                                style: TextStyle(color: mutedText),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              'Ticket price: ${event.displayPrice}',
                              style: TextStyle(color: mutedText),
                            ),
                            Text(
                              'Total tickets: ${event.totalTickets}',
                              style: TextStyle(color: mutedText),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<_EventAction>(
                        tooltip: 'Event options',
                        onSelected: (action) {
                          switch (action) {
                            case _EventAction.edit:
                              openEventForm(event: event);
                              break;
                            case _EventAction.delete:
                              deleteEvent(event);
                              break;
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem<_EventAction>(
                            value: _EventAction.edit,
                            child: Text('Edit'),
                          ),
                          PopupMenuItem<_EventAction>(
                            value: _EventAction.delete,
                            child: Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: () => openEventForm(),
          icon: const Icon(Icons.add),
          label: const Text('Create event'),
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _EventForm extends StatefulWidget {
  const _EventForm({this.event});

  final Eventmodel? event;

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  final nameController = TextEditingController();
  final venueController = TextEditingController();
  final descriptionController = TextEditingController();
  final ticketController = TextEditingController();
  final amountController = TextEditingController();
  final dateTimeController = TextEditingController();

  String? selectedCategory;
  DateTime? selectedDateTime;

  @override
  void initState() {
    super.initState();

    final event = widget.event;
    if (event == null) return;

    nameController.text = event.event;
    venueController.text = event.venue;
    descriptionController.text = event.description;
    ticketController.text = event.totalTickets.toString();
    amountController.text = event.ticketPrice.toStringAsFixed(2);
    selectedCategory = event.category;
    selectedDateTime = event.startsAt?.toUtc().add(_pakistanOffset);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    updateDateTimeText();
  }

  @override
  void dispose() {
    nameController.dispose();
    venueController.dispose();
    descriptionController.dispose();
    ticketController.dispose();
    amountController.dispose();
    dateTimeController.dispose();
    super.dispose();
  }

  void updateDateTimeText() {
    final dateTime = selectedDateTime;
    if (dateTime == null) return;

    final date = MaterialLocalizations.of(context).formatCompactDate(dateTime);
    final time = TimeOfDay.fromDateTime(dateTime).format(context);
    dateTimeController.text = '$date · $time';
  }

  Future<void> selectDateTime() async {
    FocusScope.of(context).unfocus();

    final pakistanNow = DateTime.now().toUtc().add(_pakistanOffset);
    final initial = selectedDateTime ?? pakistanNow;

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1910),
      lastDate: DateTime(3000),
    );

    if (!mounted || date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );

    if (!mounted || time == null) return;

    selectedDateTime = DateTime.utc(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    updateDateTimeText();
  }

  void saveEvent() {
    final title = nameController.text.trim();
    final venue = venueController.text.trim();
    final description = descriptionController.text.trim();
    final category = selectedCategory;
    final dateTime = selectedDateTime;
    final tickets = int.tryParse(ticketController.text.trim());
    final amount = double.tryParse(amountController.text.trim());

    if (title.isEmpty ||
        venue.isEmpty ||
        description.isEmpty ||
        category == null ||
        dateTime == null) {
      Get.snackbar('Event details', 'Please fill in all event fields.');
      return;
    }

    if (tickets == null ||
        tickets < 1 ||
        amount == null ||
        !amount.isFinite ||
        amount <= 0) {
      Get.snackbar('Ticket details', 'Enter a positive quantity and price.');
      return;
    }

    Navigator.pop(
      context,
      Eventmodel(
        event: title,
        category: category,
        venue: venue,
        description: description,
        totalTickets: tickets,
        ticketPrice: amount,
        startsAt: dateTime.subtract(_pakistanOffset),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isEditing = widget.event != null;

    final labelStyle = GoogleFonts.dmSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: colors.onSurface,
    );

    InputDecoration fieldDecoration(String hint, {IconData? icon}) {
      final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: theme.dividerColor),
      );

      return InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: colors.surface,
        suffixIcon: icon == null ? null : Icon(icon, color: colors.primary),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Text(
                isEditing ? 'Edit Event' : 'Create Event',
                style: GoogleFonts.dmSans(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Event', style: labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: nameController,
              textInputAction: TextInputAction.next,
              decoration: fieldDecoration('e.g. Future Tech Summit'),
            ),
            const SizedBox(height: 15),
            Text('Category', style: labelStyle),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              isExpanded: true,
              decoration: fieldDecoration('Select category'),
              items: const [
                DropdownMenuItem<String>(
                  value: 'Workshop',
                  child: Text('Workshops'),
                ),
                DropdownMenuItem<String>(
                  value: 'Tech Event',
                  child: Text('Tech Event'),
                ),
              ],
              onChanged: (value) {
                setState(() => selectedCategory = value);
              },
            ),
            const SizedBox(height: 15),
            Text('Date & time (PKT)', style: labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: dateTimeController,
              readOnly: true,
              onTap: selectDateTime,
              decoration: fieldDecoration(
                'Select date and time',
                icon: Icons.calendar_month,
              ),
            ),
            const SizedBox(height: 15),
            Text('Venue', style: labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: venueController,
              textInputAction: TextInputAction.next,
              decoration: fieldDecoration('e.g. Expo Hall A'),
            ),
            const SizedBox(height: 15),
            Text('Description', style: labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: descriptionController,
              minLines: 2,
              maxLines: 6,
              decoration: fieldDecoration('Enter description'),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('General tickets', style: labelStyle),
                      const SizedBox(height: 8),
                      TextField(
                        controller: ticketController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: fieldDecoration('100'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Amount', style: labelStyle),
                      const SizedBox(height: 8),
                      TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: fieldDecoration('Rs 2500'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: saveEvent,
                    child: Text(isEditing ? 'Save changes' : 'Create'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'shelter.dart';
import 'api_config.dart';

/// =======================
/// PET MODEL
/// =======================
class Pet {
  final int id;
  final String name;

  Pet({required this.id, required this.name});

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(id: json['pet_id'], name: json['pet_name']);
  }
}

class BookingScreen extends StatefulWidget {
  final Shelter shelter;
  final int userId;

  const BookingScreen({super.key, required this.shelter, required this.userId});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with SingleTickerProviderStateMixin {
  /// CALENDAR
  DateTime today = DateTime.now();
  DateTime? startDate;
  DateTime? endDate;

  int totalDays = 0;
  int totalPrice = 0;

  /// PET DROPDOWN
  List<Pet> pets = [];
  Pet? selectedPet;

  /// LOADING STATE
  bool isLoading = false;

  /// DATE INPUT MODE: 'calendar' or 'manual'
  String dateInputMode = 'calendar';

  /// MANUAL DATE CONTROLLERS
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  /// TAB ANIMATION
  late AnimationController _tabAnimController;

  // ─────────────────────────────────────────────
  //  FETCH USER PETS
  // ─────────────────────────────────────────────
  Future<List<Pet>> fetchPets() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/api/user-pets/${widget.userId}/"),
    );
    print("Pets API response: ${response.body}");
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Pet.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load pets");
    }
  }

  void loadPets() async {
    pets = await fetchPets();
    setState(() {
      if (pets.isNotEmpty) selectedPet = pets.first;
    });
  }

  // ─────────────────────────────────────────────
  //  CALCULATE
  // ─────────────────────────────────────────────
  void calculateBooking() {
    if (startDate != null && endDate != null) {
      totalDays = endDate!.difference(startDate!).inDays + 1;
      totalPrice = (widget.shelter.price * totalDays).toInt();
    } else {
      totalDays = 0;
      totalPrice = 0;
    }
  }

  // ─────────────────────────────────────────────
  //  31-DAY VALIDATION
  // ─────────────────────────────────────────────
  bool _validateDates(DateTime start, DateTime end) {
    if (start.isAfter(end)) {
      _showSnack("Start date cannot be after end date");
      return false;
    }
    final days = end.difference(start).inDays + 1;
    if (days > 31) {
      _showSnack("Maximum booking is 31 days (1 month)");
      return false;
    }
    return true;
  }

  // ─────────────────────────────────────────────
  //  MANUAL DATE PARSE
  // ─────────────────────────────────────────────
  void _applyManualDates() {
    try {
      final parts1 = _fromController.text.trim().split('/');
      final parts2 = _toController.text.trim().split('/');
      if (parts1.length != 3 || parts2.length != 3) {
        _showSnack("Enter dates in DD/MM/YYYY format");
        return;
      }
      final start = DateTime(
        int.parse(parts1[2]),
        int.parse(parts1[1]),
        int.parse(parts1[0]),
      );
      final end = DateTime(
        int.parse(parts2[2]),
        int.parse(parts2[1]),
        int.parse(parts2[0]),
      );
      if (!_validateDates(start, end)) return;
      setState(() {
        startDate = start;
        endDate = end;
        calculateBooking();
      });
      FocusScope.of(context).unfocus();
    } catch (e) {
      _showSnack("Invalid date format. Use DD/MM/YYYY");
    }
  }

  // ─────────────────────────────────────────────
  //  SEND BOOKING
  // ─────────────────────────────────────────────
  Future<void> sendBooking() async {
    if (selectedPet == null || startDate == null || endDate == null) {
      _showSnack("Select pet and dates");
      return;
    }

    setState(() => isLoading = true);

    try {
      final url = "${ApiConfig.baseUrl}/api/book-shelter/";
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": widget.userId,
          "pet_id": selectedPet!.id,
          "shelter_id": widget.shelter.id,
          "start_date": startDate!.toIso8601String().split('T')[0],
          "end_date": endDate!.toIso8601String().split('T')[0],
        }),
      );

      print("Status code: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _showSnack(data["message"]);
        Navigator.pop(context);
      } else if (response.statusCode == 400) {
        final data = jsonDecode(response.body);
        _showSnack(data["error"] ?? "Failed to send booking");
      } else {
        _showSnack("Failed to send booking");
      }
    } catch (e) {
      print("Error sending booking: $e");
      _showSnack("Server error");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  String _fmt(DateTime? d) =>
      d != null ? "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}" : "--";

  @override
  void initState() {
    super.initState();
    _tabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    loadPets();
  }

  @override
  void dispose() {
    _tabAnimController.dispose();
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0EB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF5D4037)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Book Shelter",
          style: TextStyle(
            color: Color(0xFF4E342E),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Shelter Card ─────────────────────────────
            _ShelterInfoCard(shelter: widget.shelter),

            const SizedBox(height: 20),

            // ── Pet Selector ─────────────────────────────
            _sectionLabel("Select Pet", Icons.pets),
            const SizedBox(height: 10),
            _PetDropdown(
              pets: pets,
              selectedPet: selectedPet,
              onChanged: (p) => setState(() => selectedPet = p),
            ),

            const SizedBox(height: 24),

            // ── Date Input Toggle ────────────────────────
            _sectionLabel("Select Dates", Icons.date_range_rounded),
            const SizedBox(height: 4),
            _LimitBadge(),
            const SizedBox(height: 12),

            // Toggle buttons
            _DateModeToggle(
              mode: dateInputMode,
              onChanged: (m) => setState(() => dateInputMode = m),
            ),

            const SizedBox(height: 16),

            // Calendar OR Manual input
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: dateInputMode == 'calendar'
                  ? _CalendarPicker(
                key: const ValueKey('calendar'),
                today: today,
                startDate: startDate,
                endDate: endDate,
                onRangeSelected: (start, end, focused) {
                  if (start != null && end != null) {
                    if (!_validateDates(start, end)) return;
                  }
                  setState(() {
                    startDate = start;
                    endDate = end;
                    calculateBooking();
                  });
                },
              )
                  : _ManualDatePicker(
                key: const ValueKey('manual'),
                fromController: _fromController,
                toController: _toController,
                onApply: _applyManualDates,
                onFromTap: () => _pickDate(isStart: true),
                onToTap: () => _pickDate(isStart: false),
              ),
            ),

            const SizedBox(height: 20),

            // ── Summary Card ─────────────────────────────
            _BookingSummaryCard(
              startDate: startDate,
              endDate: endDate,
              totalDays: totalDays,
              totalPrice: totalPrice,
              fmt: _fmt,
            ),

            const SizedBox(height: 24),

            // ── Confirm Button ───────────────────────────
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D4037),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                ),
                onPressed: isLoading ? null : sendBooking,
                child: isLoading
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                    : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      "Confirm Booking",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  NATIVE DATE PICKER (for manual mode tapping)
  // ─────────────────────────────────────────────
  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? (startDate ?? now) : (endDate ?? startDate ?? now),
      firstDate: now,
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF5D4037),
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );

    if (picked == null) return;

    if (isStart) {
      final formatted = _fmt(picked);
      _fromController.text = formatted;
      setState(() {
        startDate = picked;
        if (endDate != null && !_validateDates(picked, endDate!)) {
          endDate = null;
          _toController.clear();
        }
        calculateBooking();
      });
    } else {
      if (startDate == null) {
        _showSnack("Please select a start date first");
        return;
      }
      if (!_validateDates(startDate!, picked)) return;
      final formatted = _fmt(picked);
      _toController.text = formatted;
      setState(() {
        endDate = picked;
        calculateBooking();
      });
    }
  }

  Widget _sectionLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF5D4037), size: 20),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4E342E),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  SHELTER INFO CARD
// ─────────────────────────────────────────────
class _ShelterInfoCard extends StatelessWidget {
  final Shelter shelter;
  const _ShelterInfoCard({required this.shelter});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(blurRadius: 12, color: Colors.black.withOpacity(0.07)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F0EB),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.home_rounded, size: 36, color: Color(0xFF5D4037)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shelter.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4E342E),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  "${shelter.area}, ${shelter.city}",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5D4037).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "₹${shelter.price.toInt()} / day",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5D4037),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PET DROPDOWN
// ─────────────────────────────────────────────
class _PetDropdown extends StatelessWidget {
  final List<Pet> pets;
  final Pet? selectedPet;
  final ValueChanged<Pet?> onChanged;

  const _PetDropdown({
    required this.pets,
    required this.selectedPet,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(blurRadius: 8, color: Colors.black.withOpacity(0.05)),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Pet>(
          isExpanded: true,
          hint: const Text("Choose your pet"),
          value: pets.contains(selectedPet) ? selectedPet : null,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF5D4037)),
          items: pets.map<DropdownMenuItem<Pet>>((Pet pet) {
            return DropdownMenuItem<Pet>(
              value: pet,
              child: Row(
                children: [
                  const Icon(Icons.pets, size: 18, color: Color(0xFF5D4037)),
                  const SizedBox(width: 10),
                  Text(pet.name),
                ],
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  LIMIT BADGE
// ─────────────────────────────────────────────
class _LimitBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.info_outline, size: 14, color: Colors.amber.shade800),
          const SizedBox(width: 6),
          Text(
            "Maximum 31 days per booking",
            style: TextStyle(
              fontSize: 12,
              color: Colors.amber.shade800,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DATE MODE TOGGLE
// ─────────────────────────────────────────────
class _DateModeToggle extends StatelessWidget {
  final String mode;
  final ValueChanged<String> onChanged;

  const _DateModeToggle({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(blurRadius: 8, color: Colors.black.withOpacity(0.05)),
        ],
      ),
      child: Row(
        children: [
          _toggleBtn("calendar", "📅  Calendar", mode, onChanged),
          _toggleBtn("manual", "⌨️  Enter Dates", mode, onChanged),
        ],
      ),
    );
  }

  Widget _toggleBtn(
      String value, String label, String current, ValueChanged<String> onTap) {
    final selected = current == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF5D4037) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey.shade600,
                fontWeight:
                selected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CALENDAR PICKER
// ─────────────────────────────────────────────
class _CalendarPicker extends StatelessWidget {
  final DateTime today;
  final DateTime? startDate;
  final DateTime? endDate;
  final Function(DateTime?, DateTime?, DateTime) onRangeSelected;

  const _CalendarPicker({
    super.key,
    required this.today,
    required this.startDate,
    required this.endDate,
    required this.onRangeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(0.06)),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.now(),
        lastDay: DateTime(2030),
        focusedDay: today,
        rangeSelectionMode: RangeSelectionMode.toggledOn,
        rangeStartDay: startDate,
        rangeEndDay: endDate,
        onRangeSelected: onRangeSelected,
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFF4E342E),
          ),
          leftChevronIcon:
          Icon(Icons.chevron_left, color: Color(0xFF5D4037)),
          rightChevronIcon:
          Icon(Icons.chevron_right, color: Color(0xFF5D4037)),
        ),
        calendarStyle: CalendarStyle(
          todayDecoration: BoxDecoration(
            color: const Color(0xFF5D4037).withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          rangeStartDecoration: const BoxDecoration(
            color: Color(0xFF5D4037),
            shape: BoxShape.circle,
          ),
          rangeEndDecoration: const BoxDecoration(
            color: Color(0xFF5D4037),
            shape: BoxShape.circle,
          ),
          rangeHighlightColor: const Color(0xFFD7CCC8),
          withinRangeTextStyle: const TextStyle(color: Color(0xFF4E342E)),
          selectedDecoration: const BoxDecoration(
            color: Color(0xFF5D4037),
            shape: BoxShape.circle,
          ),
          weekendTextStyle: const TextStyle(color: Color(0xFF8D6E63)),
        ),
        daysOfWeekStyle: const DaysOfWeekStyle(
          weekdayStyle: TextStyle(
              color: Color(0xFF8D6E63), fontWeight: FontWeight.w600),
          weekendStyle: TextStyle(
              color: Color(0xFFBCAAA4), fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  MANUAL DATE PICKER
// ─────────────────────────────────────────────
class _ManualDatePicker extends StatelessWidget {
  final TextEditingController fromController;
  final TextEditingController toController;
  final VoidCallback onApply;
  final VoidCallback onFromTap;
  final VoidCallback onToTap;

  const _ManualDatePicker({
    super.key,
    required this.fromController,
    required this.toController,
    required this.onApply,
    required this.onFromTap,
    required this.onToTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(0.06)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _DateField(
                  label: "From Date",
                  icon: Icons.flight_takeoff_rounded,
                  controller: fromController,
                  hint: "DD/MM/YYYY",
                  onTap: onFromTap,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateField(
                  label: "To Date",
                  icon: Icons.flight_land_rounded,
                  controller: toController,
                  hint: "DD/MM/YYYY",
                  onTap: onToTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onApply,
              icon: const Icon(Icons.check_rounded, color: Color(0xFF5D4037)),
              label: const Text(
                "Apply Dates",
                style: TextStyle(
                  color: Color(0xFF5D4037),
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xFF5D4037)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tap the field icon to use date picker, or type manually",
            style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hint;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF8D6E63),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.datetime,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            suffixIcon: IconButton(
              icon: Icon(icon, color: const Color(0xFF5D4037), size: 20),
              onPressed: onTap,
            ),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF5D4037)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            filled: true,
            fillColor: const Color(0xFFF5F0EB),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  BOOKING SUMMARY CARD
// ─────────────────────────────────────────────
class _BookingSummaryCard extends StatelessWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final int totalDays;
  final int totalPrice;
  final String Function(DateTime?) fmt;

  const _BookingSummaryCard({
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.totalPrice,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(0.06)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Booking Summary",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF4E342E),
            ),
          ),
          const SizedBox(height: 14),
          _summaryRow(Icons.flight_takeoff_rounded, "Check-in", fmt(startDate)),
          const SizedBox(height: 10),
          _summaryRow(Icons.flight_land_rounded, "Check-out", fmt(endDate)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today_rounded,
                      size: 16, color: Color(0xFF8D6E63)),
                  const SizedBox(width: 8),
                  Text(
                    "$totalDays day${totalDays == 1 ? '' : 's'}",
                    style: const TextStyle(color: Color(0xFF8D6E63)),
                  ),
                ],
              ),
              Text(
                totalDays > 0 ? "₹$totalPrice" : "--",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Color(0xFF5D4037),
                ),
              ),
            ],
          ),
          if (totalDays > 0) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "Total Amount",
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF8D6E63)),
        const SizedBox(width: 8),
        Text(label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF4E342E),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
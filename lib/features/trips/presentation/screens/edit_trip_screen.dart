import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tripmate/core/theme/app_theme.dart';

import '../../data/models/trip_model.dart';
import '../bloc/trip_bloc.dart';
import '../bloc/trip_state.dart';

class EditTripScreen extends StatefulWidget {
  final TripModel trip;

  const EditTripScreen({super.key, required this.trip});

  @override
  State<EditTripScreen> createState() => _EditTripScreenState();
}

class _EditTripScreenState extends State<EditTripScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _startingLocationController;
  late final TextEditingController _destinationController;
  late final TextEditingController _budgetController;
  late final TextEditingController _interestsController;

  late DateTime _startDate;
  late DateTime _endDate;
  late int _travellers;

  late String _transport;
  late String _accommodation;
  late String _travelType;

  @override
  void initState() {
    super.initState();

    final trip = widget.trip;

    _startingLocationController = TextEditingController(
      text: trip.startingLocation,
    );
    _destinationController = TextEditingController(text: trip.destination);
    _budgetController = TextEditingController(text: trip.budget.toString());

    _interestsController = TextEditingController(
      text: trip.interests.join(', '),
    );

    _startDate = trip.startDate;
    _endDate = trip.endDate;
    _travellers = trip.travellers;

    _transport = trip.transport;
    _accommodation = trip.accommodation;
    _travelType = trip.travelType;
  }

  @override
  void dispose() {
    _startingLocationController.dispose();
    _destinationController.dispose();
    _budgetController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(bool isStartDate) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );

    if (selectedDate == null || !mounted) return;

    setState(() {
      if (isStartDate) {
        _startDate = selectedDate;

        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = selectedDate;
      }
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _updateTrip() {
    if (!_formKey.currentState!.validate()) return;

    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date cannot be before start date')),
      );
      return;
    }

    final budget = double.tryParse(_budgetController.text.trim());

    if (budget == null || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget')),
      );
      return;
    }

    final updatedTrip = widget.trip.copyWith(
      startingLocation: _startingLocationController.text.trim(),
      destination: _destinationController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      travellers: _travellers,
      budget: budget,
      transport: _transport,
      accommodation: _accommodation,
      travelType: _travelType,
      interests: _interestsController.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
    );

    context.push('/update-itinerary-preview', extra: updatedTrip);
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final dropdownItems = items.toSet().toList();
    if (!dropdownItems.contains(value)) {
      dropdownItems.insert(0, value);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        items: dropdownItems.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TripBloc, TripState>(
      listener: (context, state) {
        if (state is TripUpdateSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          Navigator.pop(context, true);
        } else if (state is TripUpdateError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        if (state is TripUpdating) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Edit Trip')),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppTheme.blueAccentColor,
                        AppTheme.purpleAccentColor,
                        AppTheme.orangeAccentColor,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.edit_calendar_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Refine your journey',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Update the details for ${widget.trip.destination}.',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                _buildTextField(
                  label: 'Starting Location',
                  controller: _startingLocationController,
                ),
                _buildTextField(
                  label: 'Destination',
                  controller: _destinationController,
                ),
                const SizedBox(height: 4),

                const Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      color: AppTheme.blueAccentColor,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Travel Dates',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _selectDate(true),
                        child: Text('Start: ${_formatDate(_startDate)}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _selectDate(false),
                        child: Text('End: ${_formatDate(_endDate)}'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Row(
                  children: [
                    Icon(
                      Icons.people_alt_rounded,
                      color: AppTheme.orangeAccentColor,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Travellers',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: _travellers > 1
                          ? () => setState(() => _travellers--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$_travellers', style: const TextStyle(fontSize: 18)),
                    IconButton(
                      onPressed: _travellers < 20
                          ? () => setState(() => _travellers++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                _buildTextField(
                  label: 'Budget (INR)',
                  controller: _budgetController,
                  keyboardType: TextInputType.number,
                ),
                _buildDropdown(
                  label: 'Transport',
                  value: _transport,
                  items: ['Flight', 'Train', 'Bus', 'Car', 'Bike'],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _transport = value);
                    }
                  },
                ),
                _buildDropdown(
                  label: 'Accommodation',
                  value: _accommodation,
                  items: [
                    'Hotel',
                    'Resort',
                    'Hostel',
                    'Homestay',
                    'No Preference',
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _accommodation = value);
                    }
                  },
                ),
                _buildDropdown(
                  label: 'Travel Type',
                  value: _travelType,
                  items: ['Solo', 'Family', 'Friends', 'Couple', 'Business'],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _travelType = value);
                    }
                  },
                ),
                _buildTextField(
                  label: 'Interests',
                  controller: _interestsController,
                  hint: 'Adventure, Nature, Food',
                ),

                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _updateTrip,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.purpleAccentColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Update Trip'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

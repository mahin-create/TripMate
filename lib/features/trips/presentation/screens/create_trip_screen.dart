import 'package:flutter/material.dart';
import 'package:tripmate/core/theme/app_theme.dart';

import '../../domain/entities/trip_draft.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/trip_bloc.dart';
import '../bloc/trip_state.dart';

class CreateTripScreen extends StatefulWidget {
  final String? initialDestination;

  const CreateTripScreen({super.key, this.initialDestination});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();

  final _startingController = TextEditingController();
  final _destinationController = TextEditingController();
  final _budgetController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;

  int _travellers = 1;

  String _transport = 'Any';
  String _accommodation = 'Any';
  String _travelType = 'Adventure';

  final List<String> _availableInterests = [
    'Nature',
    'Adventure',
    'Food',
    'Culture',
    'Shopping',
    'Beaches',
    'History',
    'Photography',
  ];

  final List<String> _selectedInterests = [];

  @override
  void initState() {
    super.initState();

    if (widget.initialDestination != null) {
      _destinationController.text = widget.initialDestination!;
    }
  }

  @override
  void dispose() {
    _startingController.dispose();
    _destinationController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(bool isStartDate) async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (_startDate ?? now)
          : (_endDate ?? _startDate ?? now),
      firstDate: isStartDate
          ? DateTime(now.year, now.month, now.day)
          : (_startDate ?? DateTime(now.year, now.month, now.day)),
      lastDate: DateTime(now.year + 5),
    );

    if (selectedDate == null || !mounted) return;

    setState(() {
      if (isStartDate) {
        _startDate = selectedDate;

        if (_endDate != null && _endDate!.isBefore(selectedDate)) {
          _endDate = null;
        }
      } else {
        _endDate = selectedDate;
      }
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void _createTrip() {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your travel dates.')),
      );
      return;
    }

    if (_selectedInterests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one interest.')),
      );
      return;
    }

    final trip = TripDraft(
      startingLocation: _startingController.text.trim(),
      destination: _destinationController.text.trim(),
      startDate: _startDate!,
      endDate: _endDate!,
      travellers: _travellers,
      budget: double.parse(_budgetController.text.trim()),
      transport: _transport,
      accommodation: _accommodation,
      travelType: _travelType,
      interests: List.unmodifiable(_selectedInterests),
    );

    context.push('/itinerary', extra: trip);
  }

  Widget _sectionTitle(String title, String subtitle) {
    final accent = switch (title) {
      'Destination' => AppTheme.blueAccentColor,
      'Travel dates' => AppTheme.purpleAccentColor,
      'Travellers' => AppTheme.orangeAccentColor,
      'Budget' => AppTheme.amberAccentColor,
      'Travel preferences' => AppTheme.secondaryColor,
      _ => AppTheme.primaryColor,
    };
    final icon = switch (title) {
      'Destination' => Icons.place_rounded,
      'Travel dates' => Icons.calendar_month_rounded,
      'Travellers' => Icons.people_alt_rounded,
      'Budget' => Icons.account_balance_wallet_rounded,
      'Travel preferences' => Icons.tune_rounded,
      _ => Icons.interests_rounded,
    };

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter $label';
        }

        if (keyboardType == TextInputType.number &&
            double.tryParse(value.trim()) == null) {
          return 'Please enter a valid amount';
        }

        if (keyboardType == TextInputType.number &&
            (double.tryParse(value.trim()) ?? 0) <= 0) {
          return 'Budget must be greater than zero';
        }

        return null;
      },
    );
  }

  Widget _dateTile({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.calendar_month),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: Text(_formatDate(date), style: const TextStyle(fontSize: 13)),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      items: options.map((option) {
        return DropdownMenuItem(value: option, child: Text(option));
      }).toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TripBloc, TripState>(
      listener: (context, state) {
        if (state is TripOperationSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          context.go('/my-trips');
        }

        if (state is TripError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        if (state is TripLoading) {
          return const Scaffold(
            backgroundColor: AppTheme.backgroundColor,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Plan Your Trip')),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Your next adventure starts here!',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tell us about your travel plans.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 28),

                  _sectionTitle(
                    'Destination',
                    'Where would you like to travel?',
                  ),
                  const SizedBox(height: 16),

                  _textField(
                    controller: _startingController,
                    label: 'Starting location',
                    hint: 'Example: Tirupur',
                    icon: Icons.my_location,
                  ),
                  const SizedBox(height: 14),

                  _textField(
                    controller: _destinationController,
                    label: 'Destination',
                    hint: 'Example: Ooty',
                    icon: Icons.location_on_outlined,
                  ),

                  const SizedBox(height: 28),

                  _sectionTitle(
                    'Travel dates',
                    'Select your departure and return dates.',
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      _dateTile(
                        label: 'Start date',
                        date: _startDate,
                        onTap: () => _selectDate(true),
                      ),
                      const SizedBox(width: 12),
                      _dateTile(
                        label: 'End date',
                        date: _endDate,
                        onTap: _startDate == null
                            ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Select the start date first.',
                                    ),
                                  ),
                                );
                              }
                            : () => _selectDate(false),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  _sectionTitle(
                    'Travellers',
                    'How many people are travelling?',
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      IconButton(
                        onPressed: _travellers > 1
                            ? () => setState(() => _travellers--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        '$_travellers',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: _travellers < 20
                            ? () => setState(() => _travellers++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                      const Text('People'),
                    ],
                  ),

                  const SizedBox(height: 28),

                  _sectionTitle(
                    'Budget',
                    'Set your estimated total trip budget.',
                  ),
                  const SizedBox(height: 16),

                  _textField(
                    controller: _budgetController,
                    label: 'Budget in INR (₹)',
                    hint: 'Example: 15000',
                    icon: Icons.currency_rupee,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 28),

                  _sectionTitle(
                    'Travel preferences',
                    'Choose the options you prefer.',
                  ),
                  const SizedBox(height: 16),

                  _dropdown(
                    label: 'Transport',
                    value: _transport,
                    options: ['Any', 'Car', 'Bus', 'Train', 'Flight', 'Bike'],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _transport = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  _dropdown(
                    label: 'Accommodation',
                    value: _accommodation,
                    options: [
                      'Any',
                      'Budget Hotel',
                      'Luxury Hotel',
                      'Resort',
                      'Hostel',
                      'Homestay',
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _accommodation = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  _dropdown(
                    label: 'Travel type',
                    value: _travelType,
                    options: [
                      'Adventure',
                      'Family',
                      'Friends',
                      'Solo',
                      'Couple',
                      'Relaxation',
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _travelType = value);
                      }
                    },
                  ),

                  const SizedBox(height: 28),

                  _sectionTitle(
                    'Interests',
                    'Select what you would like to experience.',
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _availableInterests.map((interest) {
                      final selected = _selectedInterests.contains(interest);

                      return FilterChip(
                        label: Text(interest),
                        selected: selected,
                        onSelected: (value) {
                          setState(() {
                            if (value) {
                              _selectedInterests.add(interest);
                            } else {
                              _selectedInterests.remove(interest);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _createTrip,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.blueAccentColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Generate Itinerary',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.arrow_forward),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

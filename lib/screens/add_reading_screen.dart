import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/electricity_provider.dart';
import '../models/meter_reading.dart';
import '../utils/constants.dart';

class AddReadingScreen extends StatefulWidget {
  const AddReadingScreen({super.key});

  @override
  State<AddReadingScreen> createState() => _AddReadingScreenState();
}

class _AddReadingScreenState extends State<AddReadingScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _readingController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  bool _isPhotoReading = false;
  bool _isProcessingPhoto = false;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: AppConstants.animationDurationSlow,
      vsync: this,
    );
    _slideController = AnimationController(
      duration: AppConstants.animationDuration,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _readingController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Reading')),
      body: Consumer<ElectricityProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMethodSelection(),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildReadingForm(provider),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildDateSelection(),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildNotesField(),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildSubmitButton(provider),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMethodSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reading Method', style: AppConstants.subheadingStyle),
            const SizedBox(height: AppConstants.paddingMedium),
            Row(
              children: [
                Expanded(
                  child: _buildMethodCard(
                    icon: Icons.edit,
                    title: 'Manual Entry',
                    subtitle: 'Enter reading manually',
                    isSelected: !_isPhotoReading,
                    color: AppConstants.successColor,
                    onTap: () => setState(() => _isPhotoReading = false),
                  ),
                ),
                const SizedBox(width: AppConstants.paddingMedium),
                Expanded(
                  child: _buildMethodCard(
                    icon: Icons.camera_alt,
                    title: 'Photo Reading',
                    subtitle: 'Take a photo of your meter',
                    isSelected: _isPhotoReading,
                    color: AppConstants.primaryColor,
                    onTap: () => setState(() => _isPhotoReading = true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.animationDurationFast,
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color:
              isSelected ? color.withOpacity(0.1) : AppConstants.surfaceColor,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey, size: 32),
            const SizedBox(height: AppConstants.paddingSmall),
            Text(
              title,
              style: AppConstants.bodyStyle.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? color : AppConstants.textPrimaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppConstants.captionStyle.copyWith(
                fontSize: 12,
                color:
                    isSelected
                        ? color.withOpacity(0.8)
                        : AppConstants.textSecondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadingForm(ElectricityProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Meter Reading', style: AppConstants.subheadingStyle),
            const SizedBox(height: AppConstants.paddingMedium),
            if (_isPhotoReading) ...[
              _buildPhotoReadingSection(provider),
            ] else ...[
              _buildManualEntrySection(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoReadingSection(ElectricityProvider provider) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            border: Border.all(
              color: AppConstants.primaryColor.withOpacity(0.3),
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.camera_alt,
                size: 48,
                color: AppConstants.primaryColor,
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              Text(
                'Take a photo of your electricity meter',
                style: AppConstants.bodyStyle.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.paddingSmall),
              Text(
                'Make sure the meter reading is clearly visible',
                style: AppConstants.captionStyle,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.paddingMedium),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed:
                _isProcessingPhoto
                    ? null
                    : () => _processPhotoReading(provider),
            icon:
                _isProcessingPhoto
                    ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.camera_alt),
            label: Text(_isProcessingPhoto ? 'Processing...' : 'Take Photo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.paddingMedium,
              ),
            ),
          ),
        ),
        if (_readingController.text.isNotEmpty) ...[
          const SizedBox(height: AppConstants.paddingMedium),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              color: AppConstants.successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(
                color: AppConstants.successColor.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detected Reading:',
                  style: AppConstants.captionStyle.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_readingController.text} kW',
                  style: AppConstants.headingStyle.copyWith(
                    fontSize: 20,
                    color: AppConstants.successColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildManualEntrySection() {
    return Form(
      key: _formKey,
      child: TextFormField(
        controller: _readingController,
        decoration: const InputDecoration(
          labelText: 'Meter Reading (kW)',
          hintText: 'Enter the current meter reading',
          prefixIcon: Icon(Icons.speed),
        ),
        keyboardType: TextInputType.number,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter a meter reading';
          }
          final reading = double.tryParse(value);
          if (reading == null) {
            return 'Please enter a valid number';
          }
          if (reading < 0) {
            return 'Reading cannot be negative';
          }
          if (reading > AppConstants.maxMeterReading) {
            return 'Reading seems too high';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDateSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reading Date & Time', style: AppConstants.subheadingStyle),
            const SizedBox(height: AppConstants.paddingMedium),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(AppConstants.paddingSmall),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadius,
                  ),
                ),
                child: Icon(
                  Icons.calendar_today,
                  color: AppConstants.primaryColor,
                ),
              ),
              title: Text(
                DateFormat('dd MMMM yyyy').format(_selectedDate),
                style: AppConstants.bodyStyle.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                DateFormat('HH:mm').format(_selectedDate),
                style: AppConstants.captionStyle,
              ),
              trailing: const Icon(Icons.edit),
              onTap: _selectDateTime,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Notes (Optional)', style: AppConstants.subheadingStyle),
            const SizedBox(height: AppConstants.paddingMedium),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Add any notes about this reading',
                hintText: 'e.g., Monthly reading, meter replaced, etc.',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton(ElectricityProvider provider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: provider.isLoading ? null : _submitReading,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.successColor,
          padding: const EdgeInsets.symmetric(
            vertical: AppConstants.paddingLarge,
          ),
        ),
        child:
            provider.isLoading
                ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                : const Text(
                  'Save Reading',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
      ),
    );
  }

  Future<void> _processPhotoReading(ElectricityProvider provider) async {
    setState(() {
      _isProcessingPhoto = true;
    });

    try {
      final reading = await provider.processPhotoReading();
      if (reading != null) {
        setState(() {
          _readingController.text = reading.toString();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reading detected: ${reading.toStringAsFixed(2)} kW'),
            backgroundColor: AppConstants.successColor,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not detect reading from photo. Please try again or use manual entry.',
            ),
            backgroundColor: AppConstants.warningColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error processing photo: $e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    } finally {
      setState(() {
        _isProcessingPhoto = false;
      });
    }
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );

      if (time != null) {
        setState(() {
          _selectedDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _submitReading() async {
    if (_isPhotoReading && _readingController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please take a photo or switch to manual entry'),
          backgroundColor: AppConstants.warningColor,
        ),
      );
      return;
    }

    if (!_isPhotoReading && !_formKey.currentState!.validate()) {
      return;
    }

    final reading = double.tryParse(_readingController.text);
    if (reading == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid reading'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    final provider = Provider.of<ElectricityProvider>(context, listen: false);

    final meterReading = MeterReading(
      date: _selectedDate,
      reading: reading,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      isPhotoReading: _isPhotoReading,
    );

    final success = await provider.addReading(meterReading);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reading added successfully'),
          backgroundColor: AppConstants.successColor,
        ),
      );

      // Reset form
      _readingController.clear();
      _notesController.clear();
      setState(() {
        _selectedDate = DateTime.now();
        _isPhotoReading = false;
      });
    }
  }
}

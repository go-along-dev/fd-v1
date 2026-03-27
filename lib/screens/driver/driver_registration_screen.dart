import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../providers/driver_provider.dart';
import '../../utils/error_handler.dart';

class DriverRegistrationScreen extends StatefulWidget {
  const DriverRegistrationScreen({super.key});

  @override
  State<DriverRegistrationScreen> createState() => _DriverRegistrationScreenState();
}

class _DriverRegistrationScreenState extends State<DriverRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleNumberController = TextEditingController();
  final _vehicleMakeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  
  String _vehicleType = 'Sedan';
  final String _vehicleColor = 'White';
  int _seatCapacity = 4;
  double _mileageKmpl = 15.0;
  bool _isLoading = false;

  final List<String> _vehicleTypes = ['Sedan', 'SUV', 'Hatchback', 'Mini Bus'];
  final List<String> _makes = ['Maruti', 'Hyundai', 'Honda', 'Toyota', 'Mahindra', 'Tata', 'Other'];

  void _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    try {
      await context.read<DriverProvider>().registerDriver(
            vehicleNumber: _vehicleNumberController.text,
            vehicleMake: _vehicleMakeController.text,
            vehicleModel: _vehicleModelController.text,
            vehicleType: _vehicleType,
            vehicleColor: _vehicleColor,
            licenseNumber: _licenseNumberController.text,
            seatCapacity: _seatCapacity,
            mileageKmpl: _mileageKmpl,
          );
      if (mounted) {
        showSuccessSnackbar(context, 'Registration submitted!');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showErrorSnackbar(context, e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Become a Driver')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('VEHICLE DETAILS', style: AppTextStyles.labelSmall),
              const SizedBox(height: 16),
              _buildTextField(_vehicleNumberController, 'Vehicle Number (e.g. MH01AB1234)'),
              const SizedBox(height: 12),
              _buildDropdown('Vehicle Make', _vehicleMakeController.text.isEmpty ? 'Maruti' : _vehicleMakeController.text, _makes, (val) => setState(() => _vehicleMakeController.text = val!)),
              const SizedBox(height: 12),
              _buildTextField(_vehicleModelController, 'Vehicle Model (e.g. Swift, Creta)'),
              const SizedBox(height: 12),
              _buildDropdown('Vehicle Type', _vehicleType, _vehicleTypes, (val) => setState(() => _vehicleType = val!)),
              const SizedBox(height: 24),
              
              Text('PROFESSIONAL DETAILS', style: AppTextStyles.labelSmall),
              const SizedBox(height: 16),
              _buildTextField(_licenseNumberController, 'Driving License Number'),
              const SizedBox(height: 24),
              
              Text('CAPACITY & EFFICIENCY', style: AppTextStyles.labelSmall),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Seat Capacity'),
                  Row(
                    children: [
                      IconButton(onPressed: () => setState(() => _seatCapacity = (_seatCapacity > 1 ? _seatCapacity - 1 : 1)), icon: const Icon(Icons.remove_circle_outline)),
                      Text('$_seatCapacity', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(onPressed: () => setState(() => _seatCapacity = (_seatCapacity < 8 ? _seatCapacity + 1 : 8)), icon: const Icon(Icons.add_circle_outline)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Vehicle Mileage: ${_mileageKmpl.toInt()} km/L', style: const TextStyle(fontWeight: FontWeight.w500)),
              Slider(
                value: _mileageKmpl,
                min: 5,
                max: 30,
                divisions: 25,
                onChanged: (val) => setState(() => _mileageKmpl = val),
              ),
              
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Register as Driver', style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      validator: (val) => val == null || val.isEmpty ? 'Field required' : null,
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isExpanded: true,
          items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

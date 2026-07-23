import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/model/admin_models.dart';

class CreateTradeAdminScreen extends StatefulWidget {
  const CreateTradeAdminScreen({super.key});

  @override
  State<CreateTradeAdminScreen> createState() => _CreateTradeAdminScreenState();
}

class _CreateTradeAdminScreenState extends State<CreateTradeAdminScreen> {
  final _tradeNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();

  String? _selectedCategory;
  String? _selectedFpc;
  String? _selectedFarmer;
  String? _selectedLocation;
  String _selectedUnit = 'kg';
  String? _selectedDuration;

  final List<String> categories = ['Poultry', 'Dairy', 'Livestock', 'Spices', 'Crops'];
  final List<String> fpcs = ['Green Earth FPC', 'Satara Farmers FPC', 'Sahyadri Agri FPC', 'Krishna Valley FPC'];
  final List<String> farmers = ['Ramesh Patil', 'Suresh Jadhav', 'Mahadev More', 'Vijay Shinde'];
  final List<String> locations = ['Kolhapur', 'Satara', 'Sangli', 'Pune', 'Nashik'];
  final List<String> units = ['kg', 'Ton', 'Litres', 'Animals', 'Pcs'];
  final List<String> durations = ['1 Month', '3 Months', '6 Months', '1 Year'];

  @override
  void dispose() {
    _tradeNameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminDashboardController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Create Trade',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: GoangotaColors.text,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: GoangotaColors.text, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Trade Name'),
            TextField(
              controller: _tradeNameController,
              decoration: _inputDecoration('e.g. Broiler Chicken - Batch 46'),
            ),
            const SizedBox(height: 16),

            _buildLabel('Category'),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: _inputDecoration('Select Category'),
              items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
            const SizedBox(height: 16),

            _buildLabel('Assign FPC'),
            DropdownButtonFormField<String>(
              value: _selectedFpc,
              decoration: _inputDecoration('Select FPC'),
              items: fpcs.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
              onChanged: (val) => setState(() => _selectedFpc = val),
            ),
            const SizedBox(height: 16),

            _buildLabel('Assign Farmer (Optional)'),
            DropdownButtonFormField<String>(
              value: _selectedFarmer,
              decoration: _inputDecoration('Select Farmer'),
              items: farmers.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
              onChanged: (val) => setState(() => _selectedFarmer = val),
            ),
            const SizedBox(height: 16),

            _buildLabel('Location'),
            DropdownButtonFormField<String>(
              value: _selectedLocation,
              decoration: _inputDecoration('Select Location'),
              items: locations.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
              onChanged: (val) => setState(() => _selectedLocation = val),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Quantity'),
                      TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('Enter Quantity'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Unit'),
                      DropdownButtonFormField<String>(
                        value: _selectedUnit,
                        decoration: _inputDecoration('Unit'),
                        items: units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                        onChanged: (val) => setState(() => _selectedUnit = val ?? 'kg'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Price per Unit'),
                      TextField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('Enter Price (₹)'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Duration'),
                      DropdownButtonFormField<String>(
                        value: _selectedDuration,
                        decoration: _inputDecoration('Select Duration'),
                        items: durations.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                        onChanged: (val) => setState(() => _selectedDuration = val),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildLabel('Upload Images'),
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_upload_outlined, color: GoangotaColors.primary, size: 36),
                  const SizedBox(height: 6),
                  Text(
                    'Tap to upload trade photos',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  final name = _tradeNameController.text.trim();
                  if (name.isEmpty) return;

                  final qty = double.tryParse(_quantityController.text.trim()) ?? 0;
                  final price = double.tryParse(_priceController.text.trim()) ?? 0;

                  await controller.addTrade(
                    TradeManagementModel(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: name,
                      batchOrSeason: 'Batch #${DateTime.now().second}',
                      fpcName: _selectedFpc ?? 'FPC',
                      status: 'open',
                      bookedPercentage: 0,
                      category: _selectedCategory ?? 'General',
                      location: _selectedLocation ?? 'Kolhapur',
                      quantity: '$qty ${_selectedUnit ?? "kg"}',
                      price: '₹$price/${_selectedUnit ?? "kg"}',
                      imageUrl: '',
                    ),
                    rawPayload: {
                      'title': name,
                      'production_type': _selectedCategory ?? 'General',
                      'quantity': qty,
                      'unit': _selectedUnit ?? 'kg',
                      'estimated_market_price': price,
                      'location': _selectedLocation ?? 'Kolhapur',
                      'lot_identifier': 'Batch #${DateTime.now().second}',
                      'trade_status': 'OPEN',
                    },
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: GoangotaColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Publish Trade',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: GoangotaColors.text,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: GoangotaColors.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }
}

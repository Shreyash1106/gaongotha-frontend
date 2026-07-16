import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/trades_controller.dart';
import '../model/trade_model.dart';

class CreateTradeScreen extends StatefulWidget {
  final TradeModel? tradeToEdit;

  const CreateTradeScreen({super.key, this.tradeToEdit});

  @override
  State<CreateTradeScreen> createState() => _CreateTradeScreenState();
}

class _CreateTradeScreenState extends State<CreateTradeScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _tradeCodeController;
  late TextEditingController _lotIdController;
  late TextEditingController _categoryIdController;
  late TextEditingController _farmerIdController;
  late TextEditingController _breedController;
  late TextEditingController _feedController;
  late TextEditingController _yieldController;
  late TextEditingController _quantityController;
  late TextEditingController _durationController;
  late TextEditingController _advanceController;
  late TextEditingController _priceController;
  late TextEditingController _bookingPctController;
  late TextEditingController _slotsController;
  late TextEditingController _descriptionController;
  late TextEditingController _termsController;
  late TextEditingController _ownershipController;
  late TextEditingController _riskController;

  String _productionType = 'Organic';
  final List<String> _productionTypes = ['Organic', 'Conventional', 'Shade Net', 'Polyhouse', 'Free Range'];

  String _unit = 'quintal';
  final List<String> _units = ['quintal', 'kg', 'tons', 'birds', 'liters', 'units'];

  DateTime? _bookingStart;
  DateTime? _bookingEnd;
  DateTime? _productionStart;
  DateTime? _expectedSale;

  @override
  void initState() {
    super.initState();
    final controller = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());
    if (controller.categoriesList.isEmpty && !controller.isLoadingCategories.value) {
      controller.fetchCategories();
    }
    if (controller.farmersList.isEmpty && !controller.isLoadingFarmers.value) {
      controller.fetchFarmers();
    }

    final t = widget.tradeToEdit;
    _titleController = TextEditingController(text: t?.title ?? '');
    _tradeCodeController = TextEditingController(text: t?.tradeCode ?? '');
    _lotIdController = TextEditingController(text: t?.lotIdentifier ?? '');
    _categoryIdController = TextEditingController(text: t?.categoryId ?? '');
    _farmerIdController = TextEditingController(text: t?.farmerId ?? '');
    _breedController = TextEditingController(text: t?.breedOrVariety ?? '');
    _feedController = TextEditingController(text: t?.feedType ?? '');
    _yieldController = TextEditingController(text: t != null ? t.estimatedYield.toString() : '');
    _quantityController = TextEditingController(text: t != null ? t.quantity.toString() : '');
    _durationController = TextEditingController(text: t != null ? t.durationDays.toString() : '');
    _advanceController = TextEditingController(text: t != null ? t.inputAdvance.toString() : '');
    _priceController = TextEditingController(text: t != null ? t.estimatedMarketPrice.toString() : '');
    _bookingPctController = TextEditingController(text: t != null ? (t.bookingPercentage * 100).toString() : '');
    _slotsController = TextEditingController(text: t != null ? t.totalSlots.toString() : '');
    _descriptionController = TextEditingController(text: t?.description ?? '');
    _termsController = TextEditingController(text: t?.termsAndConditions ?? '');
    _ownershipController = TextEditingController(text: t?.ownershipDisclaimer ?? '');
    _riskController = TextEditingController(text: t?.riskDisclaimer ?? '');

    if (t?.productionType != null && _productionTypes.contains(t!.productionType)) {
      _productionType = t.productionType;
    }
    if (t?.unit != null && _units.contains(t!.unit)) {
      _unit = t.unit;
    }

    if (t?.bookingStartDate != null) _bookingStart = DateTime.tryParse(t!.bookingStartDate!);
    if (t?.bookingEndDate != null) _bookingEnd = DateTime.tryParse(t!.bookingEndDate!);
    if (t?.productionStartDate != null) _productionStart = DateTime.tryParse(t!.productionStartDate!);
    if (t?.expectedSaleDate != null) _expectedSale = DateTime.tryParse(t!.expectedSaleDate!);

    final now = DateTime.now();
    _bookingStart ??= now;
    _bookingEnd ??= now.add(const Duration(days: 30));
    _productionStart ??= now.add(const Duration(days: 31));
    _expectedSale ??= now.add(const Duration(days: 120));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tradeCodeController.dispose();
    _lotIdController.dispose();
    _categoryIdController.dispose();
    _farmerIdController.dispose();
    _breedController.dispose();
    _feedController.dispose();
    _yieldController.dispose();
    _quantityController.dispose();
    _durationController.dispose();
    _advanceController.dispose();
    _priceController.dispose();
    _bookingPctController.dispose();
    _slotsController.dispose();
    _descriptionController.dispose();
    _termsController.dispose();
    _ownershipController.dispose();
    _riskController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, DateTime? current, Function(DateTime) onPicked) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => onPicked(picked));
    }
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final storage = GetStorage();
    final currentFpcId = storage.read('fpc_id')?.toString() ?? storage.read('fpcId')?.toString() ?? '029b6557-69de-4fc3-8aab-907857ed71db';

    final tradeData = {
      "trade_code": _tradeCodeController.text.trim(),
      "title": _titleController.text.trim(),
      "description": _descriptionController.text.trim(),
      "category_id": _categoryIdController.text.trim(),
      "farmer_id": _farmerIdController.text.trim(),
      "fpc_id": widget.tradeToEdit?.fpcId ?? currentFpcId,
      "lot_identifier": _lotIdController.text.trim(),
      "production_type": _productionType,
      "breed_or_variety": _breedController.text.trim(),
      "feed_type": _feedController.text.trim(),
      "estimated_yield": double.tryParse(_yieldController.text.trim()) ?? 0.0,
      "quantity": double.tryParse(_quantityController.text.trim()) ?? 0.0,
      "unit": _unit,
      "duration_days": int.tryParse(_durationController.text.trim()) ?? 90,
      "input_advance": double.tryParse(_advanceController.text.trim()) ?? 0.0,
      "estimated_market_price": double.tryParse(_priceController.text.trim()) ?? 0.0,
      "booking_percentage": double.tryParse(_bookingPctController.text.trim()) ?? 20.0,
      "total_slots": int.tryParse(_slotsController.text.trim()) ?? 10,
      "booked_slots": widget.tradeToEdit?.bookedSlots ?? 0,
      "booking_start_date": DateFormat('yyyy-MM-dd').format(_bookingStart!),
      "booking_end_date": DateFormat('yyyy-MM-dd').format(_bookingEnd!),
      "production_start_date": DateFormat('yyyy-MM-dd').format(_productionStart!),
      "expected_sale_date": DateFormat('yyyy-MM-dd').format(_expectedSale!),
      "trade_status": widget.tradeToEdit?.tradeStatus ?? "OPEN",
      "terms_and_conditions": _termsController.text.trim(),
      "ownership_disclaimer": _ownershipController.text.trim(),
      "risk_disclaimer": _riskController.text.trim(),
      "is_active": true,
    };

    final controller = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : Get.put(TradesController());

    bool success;
    if (widget.tradeToEdit == null) {
      success = await controller.createNewTrade(tradeData);
    } else {
      success = await controller.updateExistingTrade(widget.tradeToEdit!.id, tradeData);
    }

    if (success) {
      AppRouter.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.tradeToEdit != null;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          isEditing ? 'Edit Trade Deal' : 'Create New Trade Deal',
          style: const TextStyle(color: Color(0xFF111827), fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1F2937), size: 20),
          onPressed: () => AppRouter.pop(),
        ),
      ),
      body: SafeArea(
        child: GetBuilder<TradesController>(
          init: Get.isRegistered<TradesController>() ? Get.find<TradesController>() : TradesController(),
          builder: (controller) {
            return Obx(() {
              if (controller.isCreatingTrade.value) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF10B981)),
                      SizedBox(height: 16),
                      Text("Saving Trade Deal...", style: TextStyle(color: Color(0xFF4B5563), fontSize: 16)),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader('Basic Details'),
                      _buildCard([
                        _buildTextInput('Trade Title *', _titleController, 'Enter trade title'),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(child: _buildTextInput('Trade Code *', _tradeCodeController, 'Enter trade code')),
                            const SizedBox(width: 12),
                            Expanded(child: _buildTextInput('Lot Identifier *', _lotIdController, 'Enter lot identifier')),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _buildTextInput('Description *', _descriptionController, 'Enter description', maxLines: 3),
                      ]),
                      const SizedBox(height: 20),
                      _buildSectionHeader('Category & Assignment'),
                      _buildCard([
                        _buildCategoryDropdown(),
                        const SizedBox(height: 14),
                        _buildFarmerDropdown(),
                      ]),

                      const SizedBox(height: 20),
                      _buildSectionHeader('Pricing & Slots'),
                      _buildCard([
                        Row(
                          children: [
                            Expanded(child: _buildNumberInput('Input Advance (₹) *', _advanceController, 'Enter input advance')),
                            const SizedBox(width: 12),
                            Expanded(child: _buildNumberInput('Est. Market Price (₹) *', _priceController, 'Enter estimated market price')),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(child: _buildNumberInput('Booking % *', _bookingPctController, 'Enter booking percentage')),
                            const SizedBox(width: 12),
                            Expanded(child: _buildNumberInput('Total Slots *', _slotsController, 'Enter total slots', isInt: true)),
                          ],
                        ),
                      ]),
                      const SizedBox(height: 20),
                      _buildSectionHeader('Timeline Schedule'),
                      _buildCard([
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateTile('Booking Start', _bookingStart, (picked) => _bookingStart = picked),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDateTile('Booking End', _bookingEnd, (picked) => _bookingEnd = picked),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateTile('Production Start', _productionStart, (picked) => _productionStart = picked),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDateTile('Expected Sale', _expectedSale, (picked) => _expectedSale = picked),
                            ),
                          ],
                        ),
                      ]),
                      const SizedBox(height: 20),
                      _buildSectionHeader('Disclaimers & Terms'),
                      _buildCard([
                        _buildTextInput('Terms & Conditions', _termsController, 'Enter terms and conditions', maxLines: 2),
                        const SizedBox(height: 14),
                        _buildTextInput('Ownership Disclaimer', _ownershipController, 'Enter ownership disclaimer', maxLines: 2),
                        const SizedBox(height: 14),
                        _buildTextInput('Risk Disclaimer', _riskController, 'Enter risk disclaimer', maxLines: 2),
                      ]),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _onSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          child: Text(
                            isEditing ? 'Update Trade Deal' : 'Create Trade Deal',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              );
            });
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: const TextStyle(color: Color(0xFF374151), fontSize: 15, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildTextInput(String label, TextEditingController controller, String hint, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF10B981))),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberInput(String label, TextEditingController controller, String hint, {bool isInt = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: isInt ? TextInputType.number : const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            if (isInt) FilteringTextInputFormatter.digitsOnly else FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
          ],
          validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF10B981))),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String label, String currentVal, List<String> items, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: currentVal,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 14)))).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF10B981))),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Obx(() {
      final controller = Get.isRegistered<TradesController>()
          ? Get.find<TradesController>()
          : Get.put(TradesController());
      final categories = controller.categoriesList;

      if (categories.isEmpty && !controller.isLoadingCategories.value) {
        Future.microtask(() => controller.fetchCategories());
      }

      if (controller.isLoadingCategories.value) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Category *', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 12), child: CircularProgressIndicator(strokeWidth: 2))),
          ],
        );
      }

      String? selectedValue;
      if (_categoryIdController.text.isNotEmpty) {
        final match = categories.firstWhereOrNull(
          (c) => c.id == _categoryIdController.text || c.name == _categoryIdController.text,
        );
        if (match != null) {
          selectedValue = match.id;
        }
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Category *', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: selectedValue,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: categories.isEmpty ? 'No categories found' : 'Select category',
              hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF10B981))),
            ),
            items: categories.map((c) {
              return DropdownMenuItem<String>(
                value: c.id,
                child: Text(c.name, style: const TextStyle(fontSize: 14)),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                _categoryIdController.text = val;
              }
            },
            validator: (val) => _categoryIdController.text.trim().isEmpty ? 'Required' : null,
          ),
        ],
      );
    });
  }

  Widget _buildFarmerDropdown() {
    return Obx(() {
      final controller = Get.isRegistered<TradesController>()
          ? Get.find<TradesController>()
          : Get.put(TradesController());
      final farmers = controller.farmersList;

      if (farmers.isEmpty && !controller.isLoadingFarmers.value) {
        Future.microtask(() => controller.fetchFarmers());
      }

      if (controller.isLoadingFarmers.value) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Assigned Farmer *', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 12), child: CircularProgressIndicator(strokeWidth: 2))),
          ],
        );
      }

      String? selectedValue;
      if (_farmerIdController.text.isNotEmpty) {
        final match = farmers.firstWhereOrNull(
          (f) => f.userId == _farmerIdController.text || f.id == _farmerIdController.text || f.name == _farmerIdController.text,
        );
        if (match != null) {
          selectedValue = match.id;
        }
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Assigned Farmer *', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: selectedValue,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: farmers.isEmpty ? 'No farmers found' : 'Select farmer partner',
              hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF10B981))),
            ),
            items: farmers.map((f) {
              final label = f.phone != null && f.phone!.isNotEmpty ? '${f.name} (${f.phone})' : f.name;
              return DropdownMenuItem<String>(
                value: f.id,
                child: Text(label, style: const TextStyle(fontSize: 14), overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                _farmerIdController.text = val;
              }
            },
            validator: (val) => _farmerIdController.text.trim().isEmpty ? 'Required' : null,
          ),
        ],
      );
    });
  }

  Widget _buildDateTile(String label, DateTime? date, Function(DateTime) onPicked) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => _selectDate(context, date, onPicked),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date != null ? DateFormat('dd MMM yyyy').format(date) : 'Select Date',
                  style: const TextStyle(color: Color(0xFF111827), fontSize: 13),
                ),
                const Icon(Icons.calendar_today_outlined, color: Color(0xFF6B7280), size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

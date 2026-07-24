import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/network_service.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/dependency_locator.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../controller/trades_controller.dart';
import '../model/trade_model.dart';
import '../../../../utils/misc/trade_unit_helper.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/misc/logger_service.dart';

class GalleryItem {
  final String key;
  final String? remoteUrl;
  final Uint8List? localBytes;

  GalleryItem({required this.key, this.remoteUrl, this.localBytes});
}

class CreateTradeScreen extends StatefulWidget {
  final TradeModel? tradeToEdit;

  const CreateTradeScreen({super.key, this.tradeToEdit});

  @override
  State<CreateTradeScreen> createState() => _CreateTradeScreenState();
}

class _CreateTradeScreenState extends State<CreateTradeScreen> {
  int _currentStep = 1; // 1 to 6 = steps, 7 = Review, 8 = Success

  // Form Keys for individual steps
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();
  final _step3Key = GlobalKey<FormState>();
  final _step4Key = GlobalKey<FormState>();
  final _step5Key = GlobalKey<FormState>();
  final _step6Key = GlobalKey<FormState>();

  // Form Controllers
  // Step 1: Basic Info
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  String? _selectedCategoryId;
  String? _selectedFarmerId;

  // Step 2: Trade & Production Details
  late TextEditingController _breedController;
  late TextEditingController _quantityController;
  late TextEditingController _durationController;
  DateTime? _bookingStart;
  DateTime? _bookingEnd;
  DateTime? _expectedSale;

  // Step 3: Location Details
  late TextEditingController _farmShedLocationController;
  late TextEditingController _villageAreaController;
  late TextEditingController _districtController;
  late TextEditingController _stateController;
  late TextEditingController _pincodeController;

  // Step 4: Financial Information
  late TextEditingController _advanceController;
  late TextEditingController _priceController;
  String _currency = 'INR';

  // Step 5: Production Specifications
  late TextEditingController _feedController;
  late TextEditingController _yieldController;
  late TextEditingController _vaccinationPlanController;
  late TextEditingController _otherSpecsController;

  // Step 6: Documents & Images
  String? _coverImageKey;
  String? _coverImageUrl;
  Uint8List? _coverLocalBytes;

  final List<GalleryItem> _galleryItems = [];

  String? _agreementKey;
  String? _agreementName;
  String? _otherDocKey;
  String? _otherDocName;

  // Upload Loaders
  bool _isUploadingCover = false;
  bool _isUploadingGallery = false;
  bool _isUploadingAgreement = false;
  bool _isUploadingOtherDoc = false;

  // Extra hidden parameters for API schema compat
  late TextEditingController _tradeCodeController;
  late TextEditingController _lotIdController;
  late TextEditingController _bookingPctController;
  late TextEditingController _slotsController;
  late TextEditingController _terms;
  late TextEditingController _ownershipController;
  late TextEditingController _riskController;
  String _productionType = 'Organic';
  final List<String> _productionTypes = ['Organic', 'Conventional', 'Shade Net', 'Polyhouse', 'Free Range'];
  String _unit = 'birds';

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

    // Step 1
    _titleController = TextEditingController(text: t?.title ?? '');
    _descriptionController = TextEditingController(text: t?.description ?? '');
    _selectedCategoryId = t?.categoryId;
    _selectedFarmerId = t?.farmerId;

    // Step 2
    _breedController = TextEditingController(text: t?.breedOrVariety ?? '');
    _quantityController = TextEditingController(text: t != null ? t.quantity.toInt().toString() : '');
    _durationController = TextEditingController(text: t != null ? t.durationDays.toString() : '120');

    // Step 3
    _farmShedLocationController = TextEditingController(text: t?.location ?? '');
    _villageAreaController = TextEditingController(text: '');
    _districtController = TextEditingController(text: '');
    _stateController = TextEditingController(text: '');
    _pincodeController = TextEditingController(text: '');

    // Step 4
    _advanceController = TextEditingController(text: t != null ? t.inputAdvance.toInt().toString() : '');
    _priceController = TextEditingController(text: t != null ? t.estimatedMarketPrice.toInt().toString() : '');
    _currency = 'INR';

    // Step 5
    _feedController = TextEditingController(text: t?.feedType ?? '');
    _yieldController = TextEditingController(text: t != null ? t.estimatedYield.toString() : '');
    _vaccinationPlanController = TextEditingController(text: '');
    _otherSpecsController = TextEditingController(text: '');

    // Step 6 / Image loading
    _coverImageKey = t?.coverImage;
    _coverImageUrl = t?.coverImage;
    if (t?.images != null) {
      for (final img in t!.images) {
        _galleryItems.add(GalleryItem(key: img, remoteUrl: img));
      }
    }

    // Extra / Legacy Compatibility
    _tradeCodeController = TextEditingController(text: t?.tradeCode ?? '');
    _lotIdController = TextEditingController(text: t?.lotIdentifier ?? '');
    _bookingPctController = TextEditingController(text: t != null ? (t.bookingPercentage * 100).toString() : '20.0');
    _slotsController = TextEditingController(text: t != null ? t.totalSlots.toString() : '10');
    _terms = TextEditingController(text: t?.termsAndConditions ?? 'Standard terms apply');
    _ownershipController = TextEditingController(text: t?.ownershipDisclaimer ?? 'FPC owned');
    _riskController = TextEditingController(text: t?.riskDisclaimer ?? 'Market risks apply');

    if (t?.productionType != null && _productionTypes.contains(t!.productionType)) {
      _productionType = t.productionType;
    }
    if (t?.unit != null) {
      _unit = t!.unit;
    }

    if (t?.bookingStartDate != null) _bookingStart = DateTime.tryParse(t!.bookingStartDate!);
    if (t?.bookingEndDate != null) _bookingEnd = DateTime.tryParse(t!.bookingEndDate!);
    if (t?.expectedSaleDate != null) _expectedSale = DateTime.tryParse(t!.expectedSaleDate!);

    final now = DateTime.now();
    _bookingStart ??= now;
    _bookingEnd ??= now.add(const Duration(days: 30));
    _expectedSale ??= now.add(const Duration(days: 120));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _breedController.dispose();
    _quantityController.dispose();
    _durationController.dispose();
    _farmShedLocationController.dispose();
    _villageAreaController.dispose();
    _districtController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _advanceController.dispose();
    _priceController.dispose();
    _feedController.dispose();
    _yieldController.dispose();
    _vaccinationPlanController.dispose();
    _otherSpecsController.dispose();

    _tradeCodeController.dispose();
    _lotIdController.dispose();
    _bookingPctController.dispose();
    _slotsController.dispose();
    _terms.dispose();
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

  Future<void> _pickCoverImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (pickedFile != null) {
      setState(() => _isUploadingCover = true);
      try {
        final bytes = await pickedFile.readAsBytes();
        final response = await getIt<NetworkService>().postFileRequest(
          EndPoint.uploadPhotoUrl,
          fileBytes: bytes,
          fileName: pickedFile.name,
        );
        if (response != null && response is Map<String, dynamic>) {
          final data = response['data'] ?? response;
          final key = data['key'] ?? 'photo/${pickedFile.name}';
          setState(() {
            _coverImageKey = key;
            _coverLocalBytes = bytes;
          });
          ToastServices.success("Upload Success", "Cover image uploaded successfully.");
        }
      } catch (e) {
        ToastServices.error("Upload Failed", e.toString());
      } finally {
        setState(() => _isUploadingCover = false);
      }
    }
  }

  Future<void> _pickGalleryImage() async {
    if (_galleryItems.length >= 3) {
      ToastServices.error("Limit Exceeded", "You can upload a maximum of 3 gallery images.");
      return;
    }
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (pickedFile != null) {
      setState(() => _isUploadingGallery = true);
      try {
        final bytes = await pickedFile.readAsBytes();
        final response = await getIt<NetworkService>().postFileRequest(
          EndPoint.uploadPhotoUrl,
          fileBytes: bytes,
          fileName: pickedFile.name,
        );
        if (response != null && response is Map<String, dynamic>) {
          final data = response['data'] ?? response;
          final key = data['key'] ?? 'photo/${pickedFile.name}';
          setState(() {
            _galleryItems.add(GalleryItem(key: key, localBytes: bytes));
          });
          ToastServices.success("Upload Success", "Gallery image added.");
        }
      } catch (e) {
        ToastServices.error("Upload Failed", e.toString());
      } finally {
        setState(() => _isUploadingGallery = false);
      }
    }
  }

  Future<void> _pickPDFDocument(bool isAgreement) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final pickedFile = result.files.first;
        List<int>? bytes = pickedFile.bytes;

        if (bytes == null && pickedFile.path != null) {
          bytes = await File(pickedFile.path!).readAsBytes();
        }

        if (bytes != null) {
          setState(() {
            if (isAgreement) {
              _isUploadingAgreement = true;
            } else {
              _isUploadingOtherDoc = true;
            }
          });

          try {
            final response = await getIt<NetworkService>().postFileRequest(
              EndPoint.uploadDocumentUrl,
              fileBytes: bytes,
              fileName: pickedFile.name,
            );

            if (response != null && response is Map<String, dynamic>) {
              final data = response['data'] ?? response;
              final key = data['key'] ?? 'document/${pickedFile.name}';
              setState(() {
                if (isAgreement) {
                  _agreementKey = key;
                  _agreementName = pickedFile.name;
                } else {
                  _otherDocKey = key;
                  _otherDocName = pickedFile.name;
                }
              });
              ToastServices.success("Upload Success", "Document uploaded successfully.");
            }
          } catch (e) {
            ToastServices.error("Upload Failed", e.toString());
          } finally {
            setState(() {
              if (isAgreement) {
                _isUploadingAgreement = false;
              } else {
                _isUploadingOtherDoc = false;
              }
            });
          }
        }
      }
    } catch (e) {
      ToastServices.error("Error", "Could not pick document: $e");
    }
  }

  void _validateAndNext() {
    bool isValid = false;
    if (_currentStep == 1) {
      isValid = _step1Key.currentState?.validate() ?? false;
      if (isValid && (_selectedCategoryId == null || _selectedFarmerId == null)) {
        ToastServices.error("Required Fields", "Please select both Category and Farmer.");
        return;
      }
      if (isValid) {
        final controller = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : null;
        final catObj = controller?.categoriesList.firstWhereOrNull((c) => c.id == _selectedCategoryId);
        _unit = TradeUnitHelper.getTradeUnitLabel(category: catObj?.name, title: _titleController.text, breedOrVariety: _breedController.text);
      }
    } else if (_currentStep == 2) {
      isValid = _step2Key.currentState?.validate() ?? false;
    } else if (_currentStep == 3) {
      isValid = _step3Key.currentState?.validate() ?? false;
    } else if (_currentStep == 4) {
      isValid = _step4Key.currentState?.validate() ?? false;
    } else if (_currentStep == 5) {
      isValid = _step5Key.currentState?.validate() ?? false;
    } else if (_currentStep == 6) {
      isValid = _step6Key.currentState?.validate() ?? false;
      if (isValid && _coverImageKey == null) {
        ToastServices.error("Required Upload", "Please upload a Cover Image.");
        return;
      }
      if (isValid && _agreementKey == null) {
        ToastServices.error("Required Upload", "Please upload the Agreement PDF.");
        return;
      }
    }

    if (isValid) {
      setState(() {
        _currentStep++;
      });
    }
  }

  Future<String> _resolveFpcId() async {
    final storage = GetStorage();
    final loggedInUserId = storage.read(LocalStorageKeyStrings.loggedInUserId)?.toString() ?? storage.read('id')?.toString() ?? '';
    final loggedInEmail = storage.read('email')?.toString() ?? storage.read('user_email')?.toString() ?? '';
    String currentFpcId = storage.read('fpc_id')?.toString() ?? storage.read('fpcId')?.toString() ?? '';

    if (currentFpcId.isNotEmpty && currentFpcId != loggedInUserId) {
      return currentFpcId;
    }

    try {
      final networkService = getIt<NetworkService>();
      final response = await networkService.getRequest(
        EndPoint.fpcsUrl,
        baseUrl: EndPoint.appBaseUrl,
      );
      List listData = [];
      if (response is List) {
        listData = response;
      } else if (response is Map<String, dynamic>) {
        if (response['data'] is List) {
          listData = response['data'];
        } else if (response['results'] is List) {
          listData = response['results'];
        }
      }

      for (var item in listData) {
        if (item is Map<String, dynamic>) {
          final uId = item['user_id']?.toString() ?? item['user']?['id']?.toString() ?? item['contact_person_user_id']?.toString();
          final email = item['email']?.toString() ?? item['user']?['email']?.toString();
          if ((uId != null && uId.isNotEmpty && uId == loggedInUserId) ||
              (email != null && email.isNotEmpty && loggedInEmail.isNotEmpty && email.toLowerCase() == loggedInEmail.toLowerCase())) {
            final realId = item['id']?.toString() ?? item['fpc_id']?.toString();
            if (realId != null && realId.isNotEmpty) {
              currentFpcId = realId;
              storage.write('fpc_id', currentFpcId);
              storage.write('fpcId', currentFpcId);
              return currentFpcId;
            }
          }
        }
      }
    } catch (e) {
      LoggerService.log("Error resolving FPC ID: $e");
    }

    return currentFpcId.isNotEmpty ? currentFpcId : loggedInUserId;
  }

  Future<void> _onCreateTradeSubmit() async {
    final currentFpcId = await _resolveFpcId();

    final tradeData = {
      if (widget.tradeToEdit != null) ...widget.tradeToEdit!.toJson(),
      "title": _titleController.text.trim(),
      "description": _descriptionController.text.trim(),
      "category_id": _selectedCategoryId,
      "farmer_id": _selectedFarmerId,
      "fpc_id": widget.tradeToEdit?.fpcId ?? currentFpcId,
      "farm_shed_location": _farmShedLocationController.text.trim(),
      "village_area": _villageAreaController.text.trim(),
      "district": _districtController.text.trim(),
      "state": _stateController.text.trim(),
      "pincode": _pincodeController.text.trim(),
      "breed_or_variety": _breedController.text.trim(),
      "quantity": double.tryParse(_quantityController.text.trim()) ?? 0.0,
      "booking_start_date": DateFormat('yyyy-MM-dd').format(_bookingStart!),
      "booking_end_date": DateFormat('yyyy-MM-dd').format(_bookingEnd!),
      "duration_days": int.tryParse(_durationController.text.trim()) ?? 120,
      "expected_sale_date": DateFormat('yyyy-MM-dd').format(_expectedSale!),
      "input_advance": double.tryParse(_advanceController.text.trim()) ?? 0.0,
      "estimated_market_price": double.tryParse(_priceController.text.trim()) ?? 0.0,
      "currency": _currency,
      "feed_type": _feedController.text.trim(),
      "estimated_yield": double.tryParse(_yieldController.text.trim()) ?? 0.0,
      "vaccination_plan": _vaccinationPlanController.text.trim(),
      "other_specifications": _otherSpecsController.text.trim(),
      "cover_image": _coverImageKey ?? '',
      "images": _galleryItems.map((item) => item.key).toList(),
      "documents": [
        if (_agreementKey != null) _agreementKey!,
        if (_otherDocKey != null) _otherDocKey!,
      ],
      // Compatibility fallback keys
      "trade_code": _tradeCodeController.text.trim().isNotEmpty 
          ? _tradeCodeController.text.trim() 
          : "TRD-${DateTime.now().millisecondsSinceEpoch}",
      "lot_identifier": _lotIdController.text.trim().isNotEmpty
          ? _lotIdController.text.trim()
          : "LOT-${DateTime.now().millisecondsSinceEpoch}",
      "production_type": _productionType,
      "unit": _unit,
      "booking_percentage": double.tryParse(_bookingPctController.text.trim()) ?? 20.0,
      "total_slots": int.tryParse(_slotsController.text.trim()) ?? 10,
      "trade_status": widget.tradeToEdit?.tradeStatus ?? "OPEN",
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
      setState(() {
        _currentStep = 8; // Switch to success page
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.tradeToEdit != null;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: _currentStep == 8
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
              title: Text(
                _currentStep == 7
                    ? 'Review Trade'
                    : (isEditing ? 'Edit Trade' : 'Create New Trade'),
                style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF1F2937), size: 22),
                onPressed: () {
                  if (_currentStep > 1) {
                    setState(() {
                      _currentStep--;
                    });
                  } else {
                    AppRouter.pop();
                  }
                },
              ),
              actions: [
                if (_currentStep < 7)
                  TextButton(
                    onPressed: () => AppRouter.pop(),
                    child: const Text(
                      'Save Draft',
                      style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
              ],
            ),
      body: SafeArea(
        child: Column(
          children: [
            if (_currentStep < 7) _buildStepIndicator(),
            Expanded(
              child: _buildStepForm(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _currentStep == 8
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                ),
                child: Row(
                children: [
                  if (_currentStep > 1) ...[
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _currentStep--;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF10B981)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'Back',
                            style: TextStyle(color: Color(0xFF10B981), fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _currentStep == 7
                            ? _onCreateTradeSubmit
                            : _validateAndNext,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(
                          _currentStep == 7
                              ? 'Create Trade'
                              : (_currentStep == 6 ? 'Review & Create' : 'Next >'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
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

  Widget _buildStepIndicator() {
    final steps = ['Basic Info', 'Details', 'Location', 'Financial', 'Specifications', 'Documents'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(steps.length, (index) {
              final stepNum = index + 1;
              final isCompleted = _currentStep > stepNum;
              final isActive = _currentStep == stepNum;

              return Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted || isActive
                            ? const Color(0xFF10B981)
                            : const Color(0xFFE5E7EB),
                      ),
                      alignment: Alignment.center,
                      child: isCompleted
                          ? const Icon(Icons.check, color: Colors.white, size: 14)
                          : Text(
                              '$stepNum',
                              style: TextStyle(
                                color: isCompleted || isActive ? Colors.white : const Color(0xFF6B7280),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                    ),
                    if (index < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: _currentStep > stepNum
                              ? const Color(0xFF10B981)
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(steps.length, (index) {
              final stepNum = index + 1;
              final isActive = _currentStep == stepNum;
              return Expanded(
                child: Text(
                  steps[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isActive ? const Color(0xFF10B981) : const Color(0xFF9CA3AF),
                    fontSize: 9,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStepForm() {
    switch (_currentStep) {
      case 1:
        return _buildStep1BasicInfo();
      case 2:
        return _buildStep2Details();
      case 3:
        return _buildStep3Location();
      case 4:
        return _buildStep4Financial();
      case 5:
        return _buildStep5Specifications();
      case 6:
        return _buildStep6Documents();
      case 7:
        return _buildStep7Review();
      case 8:
        return _buildStep8Success();
      default:
        return const Center(child: Text("Unknown Step"));
    }
  }

  // STEP 1: Basic Info
  Widget _buildStep1BasicInfo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _step1Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Basic Information'),
            _buildCard([
              _buildTextInput('Trade Title *', _titleController, 'e.g. 100 Broiler Birds', maxLength: 80),
              const SizedBox(height: 14),
              _buildCategoryDropdown(),
              const SizedBox(height: 14),
              _buildFarmerDropdown(),
              const SizedBox(height: 14),
              _buildTextInput('Description *', _descriptionController, 'Briefly describe this trade..', maxLines: 4, maxLength: 250),
            ]),
          ],
        ),
      ),
    );
  }

  // STEP 2: Trade & Production Details
  Widget _buildStep2Details() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _step2Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Trade & Production Details'),
            _buildCard([
              _buildTextInput('Breed / Variety *', _breedController, 'e.g. Cobb 400 Broiler'),
              const SizedBox(height: 14),
              _buildNumberInput('Total Quantity *', _quantityController, 'e.g. 100', isInt: true),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _buildDateTile('Book Start Date *', _bookingStart, (picked) {
                      setState(() => _bookingStart = picked);
                    }),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDateTile('Book End Date *', _bookingEnd, (picked) {
                      setState(() => _bookingEnd = picked);
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _buildNumberInput('Expected Duration * (Days)', _durationController, 'e.g. 120', isInt: true),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDateTile('Expected Sale Date *', _expectedSale, (picked) {
                      setState(() => _expectedSale = picked);
                    }),
                  ),
                ],
              ),
            ]),
          ],
        ),
      ),
    );
  }

  // STEP 3: Location Details
  Widget _buildStep3Location() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _step3Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Location Details'),
            _buildCard([
              _buildTextInput('Farm / Shed Location *', _farmShedLocationController, 'e.g. Namakkal'),
              const SizedBox(height: 14),
              _buildTextInput('Village / Area *', _villageAreaController, 'e.g. Mohanur'),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _buildTextInput('District *', _districtController, 'e.g. Namakkal'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextInput('State *', _stateController, 'e.g. Tamil Nadu'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildNumberInput('Pincode *', _pincodeController, 'e.g. 637001', isInt: true),
            ]),
          ],
        ),
      ),
    );
  }

  // STEP 4: Financial Information
  Widget _buildStep4Financial() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _step4Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Financial Information'),
            _buildCard([
              _buildNumberInput('Input Advance Payable (₹) *', _advanceController, 'e.g. 12500'),
              const SizedBox(height: 14),
              _buildNumberInput('Market Price (Ref. Only) (₹) *', _priceController, 'e.g. 16500'),
              const SizedBox(height: 14),
              _buildCurrencyDropdown(),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.info_outline, color: Color(0xFF059669), size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Market price is indicative based on previous cycles and current market trends. Not a guaranteed return.',
                        style: TextStyle(color: Color(0xFF065F46), fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  // STEP 5: Production Specifications
  Widget _buildStep5Specifications() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _step5Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Production Specifications'),
            _buildCard([
              _buildTextInput('Feed / Input Type *', _feedController, 'e.g. Poultry Feed Type 1'),
              const SizedBox(height: 14),
              _buildNumberInput('Est. Average Sale Weight (kg/bird) *', _yieldController, 'e.g. 1.8'),
              const SizedBox(height: 14),
              _buildTextInput('Vaccination Plan *', _vaccinationPlanController, 'e.g. Standard vaccination as per schedule'),
              const SizedBox(height: 14),
              _buildTextInput('Other Specifications / Notes', _otherSpecsController, 'Add any other specifications, farming practices, etc..', maxLines: 4, maxLength: 300),
            ]),
          ],
        ),
      ),
    );
  }

  // STEP 6: Documents & Images Uploads
  Widget _buildStep6Documents() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _step6Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Media & Documents'),
            
            // Cover Image Upload Header
            const Text(
              'Cover Image *',
              style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _isUploadingCover ? null : _pickCoverImage,
              child: Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                ),
                child: _isUploadingCover
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
                    : (_coverImageKey != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                _coverLocalBytes != null
                                    ? Image.memory(_coverLocalBytes!, fit: BoxFit.cover)
                                    : (_coverImageUrl != null
                                        ? Image.network(
                                            _coverImageUrl!.startsWith('http')
                                                ? _coverImageUrl!
                                                : "https://gaongotha-storage.s3.ap-south-1.amazonaws.com/$_coverImageUrl",
                                            fit: BoxFit.cover,
                                          )
                                        : const Center(child: Icon(Icons.image, color: Color(0xFF10B981), size: 48))),
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: GestureDetector(
                                    onTap: () => setState(() {
                                      _coverImageKey = null;
                                      _coverImageUrl = null;
                                      _coverLocalBytes = null;
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                      child: const Icon(Icons.close, color: Colors.white, size: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.add_photo_alternate_outlined, color: Color(0xFF9CA3AF), size: 36),
                              SizedBox(height: 8),
                              Text('Choose Cover Image', style: TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
                            ],
                          )),
              ),
            ),

            const SizedBox(height: 18),

            // Gallery Images Header
            const Text(
              'Gallery Images (Max 3)',
              style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ...List.generate(_galleryItems.length, (idx) {
                  final item = _galleryItems[idx];
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFD1D5DB)),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: item.localBytes != null
                              ? Image.memory(item.localBytes!, fit: BoxFit.cover)
                              : (item.remoteUrl != null
                                  ? Image.network(
                                      item.remoteUrl!.startsWith('http')
                                          ? item.remoteUrl!
                                          : "https://gaongotha-storage.s3.ap-south-1.amazonaws.com/${item.remoteUrl}",
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(Icons.image, color: Color(0xFF10B981))),
                        ),
                        Positioned(
                          right: 4,
                          top: 4,
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _galleryItems.removeAt(idx);
                            }),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                              child: const Icon(Icons.close, color: Colors.white, size: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if (_galleryItems.length < 3)
                  GestureDetector(
                    onTap: _isUploadingGallery ? null : _pickGalleryImage,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFD1D5DB), style: BorderStyle.solid),
                      ),
                      child: _isUploadingGallery
                          ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981), strokeWidth: 2))
                          : const Icon(Icons.add, color: Color(0xFF9CA3AF), size: 24),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 24),

            // Agreement PDF Upload card
            _buildSectionHeader('Documents (PDF)'),
            const Text(
              'Agreement *',
              style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildDocumentUploadCard(
              _agreementKey != null ? 'Agreement File' : 'Upload Agreement (PDF)',
              _agreementKey != null ? _agreementName ?? 'agreement.pdf' : 'PDF up to 10MB',
              _agreementKey != null,
              _isUploadingAgreement,
              () => _pickPDFDocument(true),
              () => setState(() {
                _agreementKey = null;
                _agreementName = null;
              }),
            ),

            const SizedBox(height: 16),

            // Other Documents PDF Upload card
            const Text(
              'Other Documents (Optional)',
              style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildDocumentUploadCard(
              _otherDocKey != null ? 'Additional File' : 'Upload Other Documents (PDF)',
              _otherDocKey != null ? _otherDocName ?? 'other_doc.pdf' : 'PDF up to 10MB',
              _otherDocKey != null,
              _isUploadingOtherDoc,
              () => _pickPDFDocument(false),
              () => setState(() {
                _otherDocKey = null;
                _otherDocName = null;
              }),
            ),
          ],
        ),
      ),
    );
  }

  // STEP 7: Review Screen
  Widget _buildStep7Review() {
    final controller = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : Get.put(TradesController());
    final catName = controller.categoriesList.firstWhereOrNull((c) => c.id == _selectedCategoryId)?.name ?? 'N/A';
    final farmerName = controller.farmersList.firstWhereOrNull((f) => f.id == _selectedFarmerId)?.name ?? 'N/A';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section 1: Basic Information
          _buildReviewHeader('Basic Information', 1),
          _buildCard([
            _buildReviewRow('Trade Title', _titleController.text),
            _buildReviewRow('Category', catName),
            _buildReviewRow('Assigned Farmer', farmerName),
            _buildReviewRow('Description', _descriptionController.text),
          ]),

          const SizedBox(height: 20),

          // Section 2: Details
          _buildReviewHeader('Trade & Production Details', 2),
          _buildCard([
            _buildReviewRow('Breed / Variety', _breedController.text),
            _buildReviewRow('Total Quantity', _quantityController.text),
            _buildReviewRow('Book Start Date', _bookingStart != null ? DateFormat('dd MMM yyyy').format(_bookingStart!) : 'N/A'),
            _buildReviewRow('Book End Date', _bookingEnd != null ? DateFormat('dd MMM yyyy').format(_bookingEnd!) : 'N/A'),
            _buildReviewRow('Expected Duration', '${_durationController.text} Days'),
            _buildReviewRow('Expected Sale Date', _expectedSale != null ? DateFormat('dd MMM yyyy').format(_expectedSale!) : 'N/A'),
          ]),

          const SizedBox(height: 20),

          // Section 3: Location
          _buildReviewHeader('Location Details', 3),
          _buildCard([
            _buildReviewRow('Farm / Shed Location', _farmShedLocationController.text),
            _buildReviewRow('Village / Area', _villageAreaController.text),
            _buildReviewRow('District', _districtController.text),
            _buildReviewRow('State', _stateController.text),
            _buildReviewRow('Pincode', _pincodeController.text),
          ]),

          const SizedBox(height: 20),

          // Section 4: Financials
          _buildReviewHeader('Financial Information', 4),
          _buildCard([
            _buildReviewRow('Input Advance', '₹ ${_advanceController.text}'),
            _buildReviewRow('Market Price', '₹ ${_priceController.text}'),
            _buildReviewRow('Currency', _currency),
          ]),

          const SizedBox(height: 20),

          // Section 5: Specs
          _buildReviewHeader('Production Specifications', 5),
          _buildCard([
            _buildReviewRow('Feed / Input Type', _feedController.text),
            _buildReviewRow('Avg Sale Weight', '${_yieldController.text} kg/bird'),
            _buildReviewRow('Vaccination Plan', _vaccinationPlanController.text),
            _buildReviewRow('Other Specs', _otherSpecsController.text.isNotEmpty ? _otherSpecsController.text : 'None'),
          ]),

          const SizedBox(height: 20),

          // Section 6: Media
          _buildReviewHeader('Media & Documents', 6),
          _buildCard([
            _buildReviewRow('Cover Image', _coverImageKey != null ? 'Uploaded' : 'No image'),
            _buildReviewRow('Gallery Images', '${_galleryItems.length} images uploaded'),
            _buildReviewRow('Agreement PDF', _agreementName ?? 'Not uploaded'),
            _buildReviewRow('Other Document', _otherDocName ?? 'None'),
          ]),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // STEP 8: Success Screen
  Widget _buildStep8Success() {
    final controller = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : Get.put(TradesController());
    final catName = controller.categoriesList.firstWhereOrNull((c) => c.id == _selectedCategoryId)?.name ?? 'N/A';

    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 48),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFECFDF5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              color: Color(0xFF10B981),
              size: 72,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            widget.tradeToEdit != null ? 'Trade Updated Successfully!' : 'Trade Created Successfully!',
            style: const TextStyle(color: Color(0xFF111827), fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            widget.tradeToEdit != null
                ? 'Your trade details have been updated and are now\nvisible to buyers.'
                : 'Your trade has been created and is now\nvisible to buyers.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 36),
          
          // Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Trade Summary', style: TextStyle(color: Color(0xFF374151), fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildSummaryRow('Trade Title', _titleController.text),
                _buildSummaryRow('Category', catName),
                _buildSummaryRow('Quantity', '${_quantityController.text} $_unit'),
                _buildSummaryRow('Book Start Date', _bookingStart != null ? DateFormat('dd MMM yyyy').format(_bookingStart!) : ''),
                _buildSummaryRow('Book End Date', _bookingEnd != null ? DateFormat('dd MMM yyyy').format(_bookingEnd!) : ''),
              ],
            ),
          ),

          const SizedBox(height: 48),

          // Actions
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                AppRouter.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('View Trade', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                AppRouter.pop();
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Go to My Trades', style: TextStyle(color: Color(0xFF4B5563), fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Reusable Widgets
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: const TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildTextInput(String label, TextEditingController controller, String hint, {int maxLines = 1, int? maxLength}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          maxLength: maxLength,
          maxLengthEnforcement: maxLength != null ? MaxLengthEnforcement.enforced : null,
          buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
          validator: (val) => val == null || val.trim().isEmpty ? 'Field is required' : null,
          style: const TextStyle(color: Color(0xFF111827), fontSize: 14),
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

  Widget _buildNumberInput(String label, TextEditingController controller, String hint, {bool isInt = false, int? maxLength}) {
    final isPincode = label.toLowerCase().contains('pincode');
    final isPrice = label.contains('₹') || label.toLowerCase().contains('price') || label.toLowerCase().contains('advance');
    final effectiveMaxLength = isPincode ? 6 : (isPrice ? 8 : (maxLength ?? 9));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: isInt ? TextInputType.number : const TextInputType.numberWithOptions(decimal: true),
          maxLength: effectiveMaxLength,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
          inputFormatters: [
            if (isInt) FilteringTextInputFormatter.digitsOnly else FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
          ],
          validator: (val) {
            if (val == null || val.trim().isEmpty) return 'Field is required';
            final cleaned = val.trim();
            if (isPincode) {
              if (cleaned.length != 6) {
                return 'Pincode must be exactly 6 digits';
              }
              if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(cleaned)) {
                return 'Enter a valid 6-digit Pincode';
              }
            } else {
              final numVal = double.tryParse(cleaned);
              if (numVal != null && numVal > 99999999) {
                return 'Value is too large (max: 9.9 Crores)';
              }
            }
            return null;
          },
          style: const TextStyle(color: Color(0xFF111827), fontSize: 14),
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

  Widget _buildCategoryDropdown() {
    final controller = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : Get.put(TradesController());
    return Obx(() {
      final categories = controller.categoriesList;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Category *', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _selectedCategoryId,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: 'Select Category',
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
              setState(() {
                _selectedCategoryId = val;
                final catObj = categories.firstWhereOrNull((c) => c.id == val);
                _unit = TradeUnitHelper.getTradeUnitLabel(category: catObj?.name, title: _titleController.text, breedOrVariety: _breedController.text);
              });
            },
          ),
        ],
      );
    });
  }

  Widget _buildFarmerDropdown() {
    final controller = Get.isRegistered<TradesController>() ? Get.find<TradesController>() : Get.put(TradesController());
    return Obx(() {
      final farmers = controller.farmersList;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Assign Farmer *', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _selectedFarmerId,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: 'Select Farmer',
              hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF10B981))),
            ),
            items: farmers.map((f) {
              return DropdownMenuItem<String>(
                value: f.id,
                child: Text(f.name, style: const TextStyle(fontSize: 14)),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedFarmerId = val;
              });
            },
          ),
        ],
      );
    });
  }

  Widget _buildCurrencyDropdown() {
    final currencies = ['INR', 'USD', 'EUR'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Currency *', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _currency,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF10B981))),
          ),
          items: currencies.map((c) {
            final symbol = c == 'INR' ? '₹' : (c == 'USD' ? '\$' : '€');
            return DropdownMenuItem<String>(
              value: c,
              child: Text('$c ($symbol)', style: const TextStyle(fontSize: 14)),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _currency = val;
              });
            }
          },
        ),
      ],
    );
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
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

  Widget _buildDocumentUploadCard(
    String title,
    String subtitle,
    bool isUploaded,
    bool isUploading,
    VoidCallback onChooseFile,
    VoidCallback onDelete,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.picture_as_pdf, color: Color(0xFFEF4444), size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFF1F2937), fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
              ],
            ),
          ),
          if (isUploading)
            const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Color(0xFF10B981), strokeWidth: 2))
          else if (isUploaded)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 20),
              onPressed: onDelete,
            )
          else
            ElevatedButton(
              onPressed: onChooseFile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF3F4F6),
                foregroundColor: const Color(0xFF374151),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text('Choose File', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }

  // Review widgets
  Widget _buildReviewHeader(String title, int stepNum) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold)),
          GestureDetector(
            onTap: () => setState(() => _currentStep = stepNum),
            child: const Text(
              'Edit',
              style: TextStyle(color: Color(0xFF10B981), fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'Not provided',
              style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
          Text(value, style: const TextStyle(color: Color(0xFF111827), fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

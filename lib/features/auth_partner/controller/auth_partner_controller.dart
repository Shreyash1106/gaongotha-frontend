import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/handle_dio_exception.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../repo/auth_partner_repo.dart';

class AuthPartnerController extends GetxController {
  final AuthPartnerRepo _repo;
  AuthPartnerController({required AuthPartnerRepo repo}) : _repo = repo;

  // Partner Sign In state
  final RxBool isFpcTabSelected = false.obs; // false = Farmer partner, true = FPC
  final signInMobileController = TextEditingController();
  final signInPasswordController = TextEditingController();
  final RxBool obscurePassword = true.obs;
  final RxBool isLoadingSignIn = false.obs;
  final RxString signInError = ''.obs;

  // Farmer Partner Signup state
  final fpNameController = TextEditingController();
  final fpEmailController = TextEditingController();
  final fpMobileController = TextEditingController();
  final fpPasswordController = TextEditingController();
  final fpDobController = TextEditingController();
  final RxBool obscureFpPassword = true.obs;
  final RxString fpGender = 'male'.obs;
  final fpLocationController = TextEditingController();
  final fpExperienceController = TextEditingController();
  final RxString fpSelectedCategory = 'Organic'.obs; // Poultry, Dairy, Paddy, Fruits, Organic
  final fpAadhaarController = TextEditingController();
  final RxString fpIdProofPath = ''.obs;
  final RxBool isLoadingSubmitFp = false.obs;

  // FPC Signup state
  final fpcCompanyNameController = TextEditingController();
  final fpcGstController = TextEditingController();
  final fpcContactPersonController = TextEditingController();
  final fpcMobileController = TextEditingController();
  final fpcEmailController = TextEditingController();
  final fpcPasswordController = TextEditingController();
  final RxBool obscureFpcPassword = true.obs;
  final fpcRegionsController = TextEditingController();
  final RxList<String> fpcSelectedCategories = ['Poultry', 'Paddy'].obs;
  final RxString fpcCertPath = ''.obs;
  final RxBool isLoadingSubmitFpc = false.obs;

  void clearSignInFields() {
    signInMobileController.clear();
    signInPasswordController.clear();
    signInError.value = '';
  }

  void clearFarmerPartnerSignupFields() {
    fpNameController.clear();
    fpEmailController.clear();
    fpMobileController.clear();
    fpPasswordController.clear();
    fpDobController.clear();
    fpLocationController.clear();
    fpExperienceController.clear();
    fpAadhaarController.clear();
    fpIdProofPath.value = '';
    fpGender.value = 'male';
    fpSelectedCategory.value = 'Organic';
  }

  void clearFpcSignupFields() {
    fpcCompanyNameController.clear();
    fpcGstController.clear();
    fpcContactPersonController.clear();
    fpcMobileController.clear();
    fpcEmailController.clear();
    fpcPasswordController.clear();
    fpcRegionsController.clear();
    fpcSelectedCategories.value = ['Poultry', 'Paddy'];
    fpcCertPath.value = '';
  }

  @override
  void onClose() {
    signInMobileController.dispose();
    signInPasswordController.dispose();
    fpNameController.dispose();
    fpEmailController.dispose();
    fpMobileController.dispose();
    fpPasswordController.dispose();
    fpDobController.dispose();
    fpLocationController.dispose();
    fpExperienceController.dispose();
    fpAadhaarController.dispose();
    fpcCompanyNameController.dispose();
    fpcGstController.dispose();
    fpcContactPersonController.dispose();
    fpcMobileController.dispose();
    fpcEmailController.dispose();
    fpcPasswordController.dispose();
    fpcRegionsController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() => obscurePassword.toggle();
  void toggleFpPasswordVisibility() => obscureFpPassword.toggle();
  void toggleFpcPasswordVisibility() => obscureFpcPassword.toggle();
  void selectTab(bool isFpc) => isFpcTabSelected.value = isFpc;

  Future<void> signIn() async {
    final mobile = signInMobileController.text.trim();
    final pass = signInPasswordController.text;
    if (mobile.isEmpty || pass.isEmpty) {
      signInError.value = 'Please enter email/mobile number and password';
      return;
    }
    signInError.value = '';
    isLoadingSignIn.value = true;
    try {
      await _repo.signIn(
        mobile: mobile,
        password: pass,
        isFpc: isFpcTabSelected.value,
      );
      isLoadingSignIn.value = false;
      AppRouter.go(AppRoutes.getRoleBasedHomeRoute());
    } catch (e) {
      isLoadingSignIn.value = false;
      final errorStr = e.toString();
      if (errorStr.contains('PENDING_APPROVAL') ||
          errorStr.toLowerCase().contains('under review') ||
          errorStr.toLowerCase().contains('pending')) {
        ToastServices.message(
            "Under Review", "Your partner account is under review by the administrator.");
        AppRouter.go(AppRoutes.applicationSubmitted);
      } else {
        String errorMessage = DioExceptionHandler.instance.getErrorMessage(e);
        signInError.value = errorMessage
            .replaceAll('Exception: ', '')
            .replaceAll('PENDING_APPROVAL: ', '');
        ToastServices.error("Login Failed", signInError.value);
      }
    }
  }

  void selectFpCategory(String category) => fpSelectedCategory.value = category;
  void selectFpGender(String gender) => fpGender.value = gender;

  void toggleFpcCategory(String category) {
    if (fpcSelectedCategories.contains(category)) {
      if (fpcSelectedCategories.length > 1) {
        fpcSelectedCategories.remove(category);
      }
    } else {
      fpcSelectedCategories.add(category);
    }
  }

  Future<void> pickFpIdProof() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (image != null) {
        fpIdProofPath.value = image.path;
      }
    } catch (e) {
      debugPrint("Error picking FP ID proof: $e");
    }
  }

  Future<void> pickFpcCertificate() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
      );
      if (result != null && result.files.single.path != null) {
        fpcCertPath.value = result.files.single.path!;
      }
    } catch (e) {
      try {
        final picker = ImagePicker();
        final image = await picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          fpcCertPath.value = image.path;
        }
      } catch (err) {
        debugPrint("Error picking FPC certificate: $err");
      }
    }
  }

  Future<void> submitFarmerPartnerApplication() async {
    if (fpNameController.text.trim().isEmpty || fpMobileController.text.trim().isEmpty) {
      ToastServices.error("Error", "Please fill in required fields.");
      return;
    }
    isLoadingSubmitFp.value = true;
    try {
      await _repo.submitFarmerPartnerApplication(
        fullName: fpNameController.text.trim(),
        mobile: fpMobileController.text.trim(),
        location: fpLocationController.text.trim(),
        experienceYears: fpExperienceController.text.trim(),
        primaryCategory: fpSelectedCategory.value,
        aadhaarId: fpAadhaarController.text.trim(),
        idProofPath: fpIdProofPath.value.isNotEmpty ? fpIdProofPath.value : null,
        email: fpEmailController.text.trim(),
        password: fpPasswordController.text,
        gender: fpGender.value,
      );
      isLoadingSubmitFp.value = false;
      ToastServices.success("Success", "Account created successfully. Your account is under review.");
      AppRouter.go(AppRoutes.applicationSubmitted);
    } catch (e) {
      isLoadingSubmitFp.value = false;
      String errorMessage = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error("Signup Failed", errorMessage.replaceAll('Exception: ', ''));
    }
  }

  Future<void> submitFpcApplication() async {
    if (fpcCompanyNameController.text.trim().isEmpty || 
        fpcGstController.text.trim().isEmpty ||
        fpcPasswordController.text.isEmpty) {
      ToastServices.error("Error", "Please fill in all required fields including password.");
      return;
    }
    isLoadingSubmitFpc.value = true;
    try {
      await _repo.submitFpcApplication(
        companyName: fpcCompanyNameController.text.trim(),
        gstNumber: fpcGstController.text.trim(),
        contactPerson: fpcContactPersonController.text.trim(),
        mobile: fpcMobileController.text.trim(),
        email: fpcEmailController.text.trim(),
        operatingRegions: fpcRegionsController.text.trim(),
        categoriesHandled: fpcSelectedCategories,
        certificatePath: fpcCertPath.value.isNotEmpty ? fpcCertPath.value : null,
        password: fpcPasswordController.text,
      );
      isLoadingSubmitFpc.value = false;
      ToastServices.success("Success", "Account created successfully. Your account is under review.");
      AppRouter.go(AppRoutes.applicationSubmitted);
    } catch (e) {
      isLoadingSubmitFpc.value = false;
      String errorMessage = DioExceptionHandler.instance.getErrorMessage(e);
      ToastServices.error("Signup Failed", errorMessage.replaceAll('Exception: ', ''));
    }
  }
}

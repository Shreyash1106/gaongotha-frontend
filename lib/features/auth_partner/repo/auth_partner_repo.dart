import '../../../../core/models/user_model.dart';

abstract class AuthPartnerRepo {
  Future<User> signIn({
    required String mobile,
    required String password,
    required bool isFpc,
  });

  Future<void> submitFarmerPartnerApplication({
    required String fullName,
    required String mobile,
    required String location,
    required String experienceYears,
    required String primaryCategory,
    required String aadhaarId,
    required String? idProofPath,
    String? email,
    String? password,
    String? gender,
  });

  Future<void> submitFpcApplication({
    required String companyName,
    required String gstNumber,
    required String contactPerson,
    required String mobile,
    required String email,
    required String operatingRegions,
    required List<String> categoriesHandled,
    required String? certificatePath,
    String? password,
  });
}

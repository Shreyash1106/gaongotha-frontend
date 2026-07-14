class LoginInputData {
  String? userEmail;
  String? userPassword;

  LoginInputData({
    this.userEmail,
    this.userPassword,
  });

  Map<String, String?> toJson() {
    return {
      'identifier': userEmail,
      'email': userEmail,
      'password': userPassword,
    };
  }
}
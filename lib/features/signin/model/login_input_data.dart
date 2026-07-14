class LoginInputData {
  String? userEmail;
  String? userPassword;

  LoginInputData({
    this.userEmail,
    this.userPassword,
  });

  Map<String, String?> toJson() {
    return {
      'email': userEmail,
      'password': userPassword,
    };
  }
}
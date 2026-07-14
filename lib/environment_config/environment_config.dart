import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../core/annotations/do_not_modify_without_approval.dart';

DotEnv dotEnv = DotEnv();

@DoNotModifyWithoutApproval(
    message:
        'This code was reviewed by Senior Developer Vaibhav. Any changes require his explicit approval.')
class EnvironmentConfiguration {
  static var baseUrlApi = dotEnv.env['BASE_URL_API'];
  static var deploymentMode = dotEnv.env['DEPLOYMENT_MODE'];
  static var transactionBaseApi = dotEnv.env['TRANSACTION_BASE_URL'];
  static var appId = dotEnv.env['APP_ID'];
}

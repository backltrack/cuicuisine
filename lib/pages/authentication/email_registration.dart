import 'package:cuicuisine/widgets/core_widgets/password_check_info.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../database/database_mgr.dart';
import '../../models/data_model.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/core_widgets/my_text_field.dart';
import '../../widgets/core_widgets/social_button.dart';

import '../../generated/l10n.dart';
import '../../utilities/string_functions.dart';
import '../404.dart';
import 'onboarding_page.dart';
import '../common/name_entry_page.dart';
import '../settings/privacy_page.dart';
import '../../widgets/core_widgets/neutral_style.dart';
import '../../themes/theme_mgr.dart';


class EmailRegistration extends StatefulWidget {
  static const String route = '/registration';

  const EmailRegistration({super.key});

  @override
  _EmailRegistrationState createState() => _EmailRegistrationState();
}

class _EmailRegistrationState extends State<EmailRegistration> {
  bool shouldInit = true; 

  TextEditingController nameEditingController = TextEditingController();
  TextEditingController lastnameEditingController = TextEditingController();
  TextEditingController emailEditingController = TextEditingController();
  TextEditingController passwordEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();

    nameEditingController.addListener(() {setState(() {});});
    lastnameEditingController.addListener(() {setState(() {});});
    emailEditingController.addListener(() {setState(() {});});
    passwordEditingController.addListener(() {setState(() {});});
  }

  bool areAllFieldsValid() {
    return nameEditingController.text != "" && lastnameEditingController.text != "" && EmailPasswordValidator.isEmailValid(emailEditingController.text) && EmailPasswordValidator.isPasswordValid(passwordEditingController.text);
  }

  @override
  void dispose() {
    super.dispose();

    nameEditingController.dispose();
    lastnameEditingController.dispose();
    emailEditingController.dispose();
    passwordEditingController.dispose();
  }

  /// 1. a code is sent to the email, 2. the account is created with this code.
  Future<void> _register() async {
    final s = S.of(context);
    final String email = emailEditingController.text.trim();
    final String? status = await DatabaseMgr().remoteMgr.sendRegistrationCode(email);
    if (!mounted) return;
    if (status == 'exists') {
      ToastNotifier().showInfo(s.registration_email_exists);
      return;
    }
    if (status == 'too_many') {
      ToastNotifier().showWarning(s.registration_code_too_many);
      return;
    }
    if (status != 'sent') {
      ToastNotifier().showError(s.registration_failed);
      return;
    }
    ToastNotifier().showInfo(s.registration_code_sent(email));
    final String? code = await askName(
      context,
      title: s.registration_code_title,
      label: s.registration_code_label,
      buttonLabel: s.registration_code_button,
      icon: FontAwesomeIcons.envelopeCircleCheck,
    );
    if (code == null || !mounted) return;

    await DatabaseMgr().remoteMgr.registerWithEmail(
      email,
      passwordEditingController.text,
      "${nameEditingController.text} ${lastnameEditingController.text}",
      code,
      onSuccess: (AppUser user) {
        if (mounted) Navigator.of(context).pushNamedAndRemoveUntil(OnboardingPage.route, (Route<dynamic> route) => false);
      },
      onFailure: (String reason) {
        if (reason == "Email already exists") {
          ToastNotifier().showInfo(s.registration_email_exists);
        } else if (reason == "Incorrect password") {
          ToastNotifier().showError(s.registration_password_invalid);
        } else if (reason == "Invalid verification code") {
          ToastNotifier().showError(s.registration_code_invalid);
        } else {
          ToastNotifier().showError(s.registration_failed);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // load params
    if (shouldInit) {
      if (ModalRoute.of(context)?.settings.arguments != null) {
        final routeArgs = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
        if (routeArgs['email'] != null) {
          emailEditingController.text = routeArgs['email']!;
          String name = routeArgs['email']!.split('@')[0];
          if (name.contains('.')) {
            String firstName = name.split('.')[0];
            if (firstName.isNotEmpty) {
              firstName = firstName[0].toUpperCase() + firstName.substring(1);
            }
            String lastName = name.split('.')[1];
            if (lastName.isNotEmpty) {
              lastName = lastName[0].toUpperCase() + lastName.substring(1);
            }
            nameEditingController.text = firstName;
            lastnameEditingController.text = lastName;
          }
          else {
            nameEditingController.text = name;
          }
        }
        else {
          Navigator.of(context).pushNamed(PageNotFound.route);
        }
      }
      else {
        Navigator.of(context).pushNamed(PageNotFound.route);
      }

      shouldInit = false;
    }

    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).registration)),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(children: <Widget>[
            // First name
            MyTextField(
              textEditingController: nameEditingController,
              label: S.of(context).auth_register_name,
              icon: FontAwesomeIcons.idCard,
              suffixIcon: nameEditingController.text != "" ? FontAwesomeIcons.circleCheck : null,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words
            ),
            // Last name
            MyTextField(
              autofocus: lastnameEditingController.text.isEmpty,
              textEditingController: lastnameEditingController,
              label: S.of(context).auth_register_lastname,
              icon: FontAwesomeIcons.idCard,
              suffixIcon: lastnameEditingController.text != "" ? FontAwesomeIcons.circleCheck : null,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words
            ),
            // email
            MyTextField(
              textEditingController: emailEditingController,
              label: S.of(context).auth_email_label,
              icon: FontAwesomeIcons.at,
              suffixIcon: EmailPasswordValidator.isEmailValid(emailEditingController.text) ? FontAwesomeIcons.circleCheck : null,
              keyboardType: TextInputType.emailAddress
            ),
            // password
            MyTextField(
              autofocus: lastnameEditingController.text.isNotEmpty,
              textEditingController: passwordEditingController,
              label: S.of(context).auth_password_label,
              icon: FontAwesomeIcons.key,
              keyboardType: TextInputType.text,
              isPassword: true
            ),
            PasswordCheckInfo(password: passwordEditingController.text),

            const SizedBox(height: 24),

            SocialButton(
              // email sign in button
              onPressed: areAllFieldsValid() ? _register : null,
              child: Text(S.of(context).registration),
            ),
            const SizedBox(height: 16),
            // GDPR: information before the account is created
            Text(
              S.of(context).privacy_registration_notice,
              textAlign: TextAlign.center,
              style: ThemeMgr.getTheme(context)!.textTheme.bodyMedium,
            ),
            TextButton(
              style: neutralTextButtonStyle(context),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyPage())),
              child: Text(S.of(context).privacy_read_policy),
            ),
          ]),
        )
      )
    );
  }

}

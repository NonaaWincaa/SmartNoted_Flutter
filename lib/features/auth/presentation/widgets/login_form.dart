import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/noti_mascot.dart';
import '../../data/auth_repository.dart';
import '../auth_controller.dart';
import 'auth_form_alert.dart';

class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({
    super.key,
    this.initialEmail,
    this.initialSuccessMessage,
    required this.onSwitchToRegister,
  });

  final String? initialEmail;
  final String? initialSuccessMessage;
  final VoidCallback onSwitchToRegister;

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  late final TextEditingController _emailCtrl;
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String _error = '';
  String _success = '';
  Map<String, String> _fieldErrors = const {};

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail ?? '');
    _success = widget.initialSuccessMessage ?? '';
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppStrings.of(ref.read(languageProvider));
    setState(() {
      _error = '';
      _success = '';
      _fieldErrors = const {};
      _loading = true;
    });

    try {
      final result = await ref.read(authRepositoryProvider).login(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          );

      if (result == null) {
        setState(() {
          _error = t.isEn
              ? 'Invalid login response from server.'
              : 'Respons login dari server tidak valid.';
        });
        return;
      }

      await ref
          .read(authControllerProvider.notifier)
          .saveSession(token: result.token, user: result.user);

      if (mounted) {
        context.go(result.user.isAdmin ? AppRoutes.admin : AppRoutes.dashboard);
      }
    } on DioException catch (e) {
      final mapped = ApiException.fromDioException(
        e,
        fallback:
            t.isEn ? 'Incorrect email or password.' : 'Email atau password salah.',
      );
      if (mounted) {
        setState(() {
          _fieldErrors = mapped.fieldErrors;
          _error = mapped.fieldErrors.isNotEmpty
              ? mapped.fieldErrors.values.first
              : mapped.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = t.genericError);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.of(ref.watch(languageProvider));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: NotiMascot(expression: NotiExpression.senang, size: 72),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(right: 48),
          child: Text(t.loginTitle, style: AppTextStyles.displayMd),
        ),
        const SizedBox(height: 6),
        Text(t.loginSubtitle, style: AppTextStyles.bodyMuted),
        const SizedBox(height: 24),
        if (_success.isNotEmpty) ...[
          AuthFormAlertBanner(message: _success, isSuccess: true),
          const SizedBox(height: 16),
        ],
        if (_error.isNotEmpty) ...[
          AuthFormAlertBanner(message: _error, isSuccess: false),
          const SizedBox(height: 16),
        ],
        AppTextField(
          controller: _emailCtrl,
          label: t.emailLabel,
          hintText: t.emailPlaceholder,
          prefixIcon: RemixIcons.mailLine,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          errorText: _fieldErrors['email'],
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _passwordCtrl,
          label: t.passwordLabel,
          hintText: t.loginPasswordPlaceholder,
          prefixIcon: RemixIcons.lock2Line,
          isPassword: true,
          textInputAction: TextInputAction.done,
          errorText: _fieldErrors['password'],
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 24),
        AppButton(
          fullWidth: true,
          size: AppButtonSize.lg,
          loading: _loading,
          onPressed: _submit,
          child: Text(_loading ? t.processing : t.loginSubmit),
        ),
        const SizedBox(height: 28),
        const Divider(color: AppColors.line, thickness: 2),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(t.loginSwitchText, style: AppTextStyles.small),
            TextButton(
              onPressed: widget.onSwitchToRegister,
              child: Text(
                t.loginSwitchLabel,
                style: AppTextStyles.label.copyWith(color: AppColors.blue600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

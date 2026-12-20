import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/noti_mascot.dart';
import '../../../../shared/widgets/toast.dart';
import '../../data/auth_repository.dart';
import 'auth_form_alert.dart';

class RegisterForm extends ConsumerStatefulWidget {
  const RegisterForm({super.key, required this.onSwitchToLogin});

  final void Function({String? email, String? successMessage}) onSwitchToLogin;

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  String _error = '';
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppStrings.of(ref.read(languageProvider));
    final clientErrors = <String, String>{};
    if (_confirmCtrl.text.isEmpty) {
      clientErrors['password_confirmation'] = t.isEn
          ? 'Password confirmation is required.'
          : 'Konfirmasi password wajib diisi.';
    } else if (_confirmCtrl.text != _passwordCtrl.text) {
      clientErrors['password_confirmation'] = t.isEn
          ? 'Password confirmation does not match.'
          : 'Konfirmasi password tidak cocok.';
    }

    if (clientErrors.isNotEmpty) {
      setState(() {
        _error = '';
        _fieldErrors = clientErrors;
      });
      return;
    }

    setState(() {
      _error = '';
      _fieldErrors = const {};
      _loading = true;
    });

    try {
      final serverMsg = await ref.read(authRepositoryProvider).register(
            name: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
            passwordConfirmation: _confirmCtrl.text,
          );
      final msg = serverMsg ??
          (t.isEn
              ? 'Account created successfully. Please sign in.'
              : 'Akun berhasil dibuat, silakan masuk.');

      if (mounted) {
        ref.read(toastProvider.notifier).success(msg);
        widget.onSwitchToLogin(
          email: _emailCtrl.text.trim(),
          successMessage: msg,
        );
      }
    } on DioException catch (e) {
      final mapped = ApiException.fromDioException(
        e,
        fallback: t.isEn
            ? 'Sign up failed. Please double-check your details.'
            : 'Pendaftaran gagal. Periksa kembali datamu.',
      );
      final perField = Map<String, String>.from(mapped.fieldErrors);

      // Mirror Register.jsx: Laravel sometimes returns password confirmation
      // mismatch under `errors.password` instead of `errors.password_confirmation`.
      final rawData = e.response?.data;
      if (rawData is Map<String, dynamic> && rawData['errors'] is Map) {
        final rawErrors = rawData['errors'] as Map;
        final rawPw = rawErrors['password'];
        final pwMsgs = rawPw is List
            ? rawPw.map((v) => v.toString()).toList()
            : (rawPw != null ? [rawPw.toString()] : <String>[]);
        String? confirmMsg;
        for (final msg in pwMsgs) {
          if (msg.toLowerCase().contains('konfirmasi password')) {
            confirmMsg = msg;
            break;
          }
        }
        if (confirmMsg != null &&
            !perField.containsKey('password_confirmation')) {
          perField['password_confirmation'] = confirmMsg;
          final remaining = pwMsgs.where((m) => m != confirmMsg).toList();
          if (remaining.isNotEmpty) {
            perField['password'] = remaining.first;
          } else {
            perField.remove('password');
          }
        }
      }

      if (mounted) {
        setState(() {
          _fieldErrors = perField;
          _error = perField.isNotEmpty ? '' : mapped.message;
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
          child: Text(t.registerTitle, style: AppTextStyles.displayMd),
        ),
        const SizedBox(height: 6),
        Text(t.registerSubtitle, style: AppTextStyles.bodyMuted),
        const SizedBox(height: 22),
        if (_error.isNotEmpty) ...[
          AuthFormAlertBanner(message: _error, isSuccess: false),
          const SizedBox(height: 16),
        ],
        AppTextField(
          controller: _nameCtrl,
          label: t.nameLabel,
          hintText: t.namePlaceholder,
          prefixIcon: RemixIcons.userSmileLine,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          errorText: _fieldErrors['name'],
          onChanged: (_) {
            if (_fieldErrors.containsKey('name')) {
              setState(() {
                _fieldErrors = Map<String, String>.from(_fieldErrors)
                  ..remove('name');
              });
            }
          },
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: _emailCtrl,
          label: t.emailLabel,
          hintText: t.emailPlaceholder,
          prefixIcon: RemixIcons.mailLine,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          errorText: _fieldErrors['email'],
          onChanged: (_) {
            if (_fieldErrors.containsKey('email')) {
              setState(() {
                _fieldErrors = Map<String, String>.from(_fieldErrors)
                  ..remove('email');
              });
            }
          },
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: _passwordCtrl,
          label: t.passwordLabel,
          hintText: t.registerPasswordPlaceholder,
          helperText: t.passwordHint,
          prefixIcon: RemixIcons.lock2Line,
          isPassword: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          errorText: _fieldErrors['password'],
          onChanged: (val) {
            final next = Map<String, String>.from(_fieldErrors)
              ..remove('password');
            if (_confirmCtrl.text.isNotEmpty) {
              if (val != _confirmCtrl.text) {
                next['password_confirmation'] = t.isEn
                    ? 'Password confirmation does not match.'
                    : 'Konfirmasi password tidak cocok.';
              } else {
                next.remove('password_confirmation');
              }
            }
            if (next.length != _fieldErrors.length ||
                next['password_confirmation'] !=
                    _fieldErrors['password_confirmation']) {
              setState(() => _fieldErrors = next);
            }
          },
        ),
        const SizedBox(height: 14),
        AppTextField(
          controller: _confirmCtrl,
          label: t.confirmPasswordLabel,
          hintText: t.confirmPasswordPlaceholder,
          prefixIcon: RemixIcons.shieldCheckLine,
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          errorText: _fieldErrors['password_confirmation'],
          onChanged: (val) {
            final next = Map<String, String>.from(_fieldErrors);
            if (val.isNotEmpty && val != _passwordCtrl.text) {
              next['password_confirmation'] = t.isEn
                  ? 'Password confirmation does not match.'
                  : 'Konfirmasi password tidak cocok.';
            } else {
              next.remove('password_confirmation');
            }
            if (next['password_confirmation'] !=
                _fieldErrors['password_confirmation']) {
              setState(() => _fieldErrors = next);
            }
          },
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 22),
        AppButton(
          fullWidth: true,
          size: AppButtonSize.lg,
          loading: _loading,
          onPressed: _submit,
          child: Text(_loading ? t.processing : t.registerSubmit),
        ),
        const SizedBox(height: 24),
        const Divider(color: AppColors.line, thickness: 2),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(t.registerSwitchText, style: AppTextStyles.small),
            TextButton(
              onPressed: () => widget.onSwitchToLogin(),
              child: Text(
                t.registerSwitchLabel,
                style: AppTextStyles.label.copyWith(color: AppColors.blue600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

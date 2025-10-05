import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/router.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/string.dart';
import '../providers/forgot_password_provider.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/form_input.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/secondary_scaffold.dart';
import '../../../core/utils/toast_utils.dart';

class ResetPasswordPage extends ConsumerStatefulWidget {
  final String userName;
  const ResetPasswordPage({super.key, required this.userName});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmNewPasswordController = TextEditingController();
  bool _loading = false;
  String? _errorMessage;

  Future<void> _onResetPasswordPressed() async {
    if (!_formKey.currentState!.validate()) return;
    if (_newPasswordController.text.trim() !=
        _confirmNewPasswordController.text.trim()) {
      setState(() {
        _errorMessage = 'Mật khẩu mới và xác nhận không khớp';
      });
      return;
    }
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    final forgotPasswordVM = ref.read(forgotPasswordViewModelProvider.notifier);
    try {
      final response = await forgotPasswordVM.resetPassword(
        userName: widget.userName,
        otp: _otpController.text.trim(),
        newPassword: _newPasswordController.text.trim(),
      );
      if (!mounted) return;
      if (response.isSuccessful) {
        ToastUtils.showSuccess(context, 'Đặt lại mật khẩu thành công.');
        GoRouter.of(context).go(RouteString.login);
      } else {
        setState(() {
          _errorMessage = response.message ?? 'Đặt lại mật khẩu thất bại.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
      if (_errorMessage != null &&
          (_errorMessage!.contains('Mã xác thực không đúng') ||
              _errorMessage!.contains('hết hạn'))) {
        if (!mounted) return;
        final resend = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('OTP không hợp lệ'),
            content: const Text(
              'Mã xác thực không đúng hoặc đã hết hạn. Bạn có muốn gửi lại mã OTP không?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Gửi lại mã'),
              ),
            ],
          ),
        );
        if (resend == true) {
          await forgotPasswordVM.sendOtp(widget.userName);
          if (!mounted) return;
          ToastUtils.showSuccess(
            context,
            'Mã OTP mới đã được gửi đến email của bạn.',
          );
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SecondaryScaffold(
      title: AppStrings.resetPasswordTitle,
      onBack: () => context.go(RouteString.login),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormInput(
                title: AppStrings.enterOtp,
                tooltip:
                    'Mã OTP đã được gửi đến email của bạn. Vui lòng kiểm tra hộp thư đến hoặc thư mục spam.',
                input: appOutlinedTextField(
                  controller: _otpController,
                  hintText: AppStrings.enterOtp,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? AppStrings.enterOtp : null,
                ),
              ),
              const SizedBox(height: 16),
              FormInput(
                title: AppStrings.enterNewPassword,
                input: appOutlinedTextField(
                  controller: _newPasswordController,
                  hintText: AppStrings.enterNewPassword,
                  obscureText: true,
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Vui lòng nhập mật khẩu mới'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              FormInput(
                title: AppStrings.confirmNewPassword,
                input: appOutlinedTextField(
                  controller: _confirmNewPasswordController,
                  hintText: AppStrings.confirmNewPassword,
                  obscureText: true,
                  validator: (v) => (v == null || v.isEmpty)
                      ? AppStrings.confirmNewPassword
                      : null,
                ),
                errorMessage: _errorMessage,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Đặt lại mật khẩu',
                loading: _loading,
                onPressed: _onResetPasswordPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

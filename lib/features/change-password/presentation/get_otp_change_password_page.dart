import 'package:cabinet_app/features/change-password/presentation/change_password_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/form_input.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/secondary_scaffold.dart';
import '../providers/change_password_provider.dart';

class GetOtpChangePasswordPage extends ConsumerStatefulWidget {
  const GetOtpChangePasswordPage({super.key});

  @override
  ConsumerState<GetOtpChangePasswordPage> createState() =>
      _GetOtpChangePasswordPageState();
}

class _GetOtpChangePasswordPageState
    extends ConsumerState<GetOtpChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  String? _errorMessage;

  Future<void> _getOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _errorMessage = null;
    });
    final notifier = ref.read(changePasswordProvider.notifier);
    await notifier.getOtp(username: _usernameController.text.trim());
    final state = ref.read(changePasswordProvider);
    if (state.success) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) =>
              ChangePasswordPage(username: _usernameController.text.trim()),
        ),
      );
    } else if (state.error != null) {
      setState(() {
        _errorMessage = state.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changePasswordProvider);
    return SecondaryScaffold(
      title: 'Lấy mã OTP',
      onBack: () => context.pop(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormInput(
                title: 'Tên đăng nhập',
                input: appOutlinedTextField(
                  controller: _usernameController,
                  hintText: 'Nhập tên đăng nhập',
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Vui lòng nhập tên đăng nhập'
                      : null,
                ),
                errorMessage: _errorMessage,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Gửi mã OTP',
                loading: state.loading,
                onPressed: state.loading ? null : _getOtp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

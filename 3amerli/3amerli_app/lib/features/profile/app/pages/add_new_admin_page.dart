import 'package:flutter/material.dart';
import 'package:amerli_app/utils/constants/app_language.dart';
import 'package:amerli_app/utils/constants/app_text_styles.dart';
import 'package:amerli_app/widgets/app_button.dart';
import 'package:amerli_app/core/ui/toast/toast_service.dart';
import 'package:amerli_app/core/dio/api_service.dart';
import 'package:amerli_app/core/config/injection.dart' as di;

class AddNewAdminPage extends StatefulWidget {
  const AddNewAdminPage({super.key});

  @override
  State<AddNewAdminPage> createState() => _AddNewAdminPageState();
}

class _AddNewAdminPageState extends State<AddNewAdminPage> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final number = _controller.text.trim();
    if (number.isEmpty || number.length < 10) {
      setState(() {
        _error = AppLanguage.invalidPhoneNumber;
        _isLoading = false;
      });
      return;
    }
    try {
      final api = di.sl<ApiService>();
      final resp = await api.post('/user/add/admin', data: {
        'phoneNumber': number,
      });
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        if (mounted) {
          ToastService.instance.showToast(context, AppLanguage.adminAddedSuccess);
          Navigator.of(context).pop();
        }
      } else {
        setState(() {
          _error = resp.data is Map && resp.data['message'] != null
              ? resp.data['message']
              : 'Failed to add admin.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLanguage.addNewAdmin,
            style: Theme.of(context).textTheme.titleLarge),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).iconTheme.color,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(AppLanguage.enterAdminNumber,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 18),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: AppLanguage.enterAdminNumber,
                  errorText: _error,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.phone),
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              const SizedBox(height: 24),
              AppButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(AppLanguage.submit,
                        style: AppTextStyles.buttonLargeBold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

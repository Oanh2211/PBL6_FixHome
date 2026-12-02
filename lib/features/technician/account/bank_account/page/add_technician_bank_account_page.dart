import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/technician/account/bank_account/api/technician_bank_account_api.dart';
import 'package:fixhome/features/technician/account/bank_account/model/technician_bank_account_model.dart';
import 'package:flutter/material.dart';

class AddTechnicianBankAccountPage extends StatefulWidget {
  const AddTechnicianBankAccountPage({super.key});

  @override
  State<AddTechnicianBankAccountPage> createState() =>
      _AddTechnicianBankAccountPageState();
}

class _AddTechnicianBankAccountPageState
    extends State<AddTechnicianBankAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _accountNumberController = TextEditingController();
  final _accountHolderController = TextEditingController();
  final _api = TechnicianBankAccountApi();

  String? _bankCode;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _accountNumberController.dispose();
    _accountHolderController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    final bankCode = _bankCode;
    if (bankCode == null) return;

    setState(() => _isSubmitting = true);
    try {
      await _api.addBankAccount(
        bankCode: bankCode,
        accountNumber: _accountNumberController.text.trim(),
        accountHolder: _accountHolderController.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on DioException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('technician.account.bank_accounts.add_error'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.borderFocused,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'technician.account.bank_accounts.add_title'.tr(),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryLight.withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'technician.account.bank_accounts.add_description'.tr(),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _bankCode,
                      decoration: _inputDecoration(
                        'technician.account.bank_accounts.bank_label'.tr(),
                      ),
                      items: [
                        for (final bank in TechnicianBankOption.supportedBanks)
                          DropdownMenuItem(
                            value: bank.code,
                            child: Text('${bank.code} · ${bank.name}'),
                          ),
                      ],
                      onChanged: _isSubmitting
                          ? null
                          : (value) => setState(() => _bankCode = value),
                      validator: (value) => value == null
                          ? 'technician.account.bank_accounts.bank_required'
                                .tr()
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _accountNumberController,
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        'technician.account.bank_accounts.account_number_label'
                            .tr(),
                        hint:
                            'technician.account.bank_accounts.account_number_hint'
                                .tr(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'technician.account.bank_accounts.account_number_required'
                              .tr();
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _accountHolderController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDecoration(
                        'technician.account.bank_accounts.account_holder_label'
                            .tr(),
                        hint:
                            'technician.account.bank_accounts.account_holder_hint'
                                .tr(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'technician.account.bank_accounts.account_holder_required'
                              .tr();
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.surface,
                    disabledBackgroundColor: AppColors.primaryLight,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.surface,
                          ),
                        )
                      : Text(
                          'technician.account.bank_accounts.add_action'.tr(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

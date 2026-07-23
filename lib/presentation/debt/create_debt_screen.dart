import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/colors.dart';
import '../../core/models/debt_entry.dart';
import '../../core/providers/debt_provider.dart';
import '../../core/utils/share_helper.dart';

class CreateDebtScreen extends ConsumerStatefulWidget {
  const CreateDebtScreen({super.key});

  @override
  ConsumerState<CreateDebtScreen> createState() => _CreateDebtScreenState();
}

class _CreateDebtScreenState extends ConsumerState<CreateDebtScreen> {
  final _formKey = GlobalKey<FormState>();
  DebtType _type = DebtType.receivable;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bkashController = TextEditingController();
  final _nagadController = TextEditingController();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  DateTime? _dueDate;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bkashController.dispose();
    _nagadController.dispose();
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final entry = DebtEntry.create(
      personName: _nameController.text.trim(),
      personPhone: _phoneController.text.trim(),
      bkashNumber: _bkashController.text.trim().isEmpty
          ? null
          : _bkashController.text.trim(),
      nagadNumber: _nagadController.text.trim().isEmpty
          ? null
          : _nagadController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      type: _type,
      reason: _reasonController.text.trim().isEmpty
          ? null
          : _reasonController.text.trim(),
      dueDate: _dueDate,
    );

    ref.read(debtProvider.notifier).addEntry(entry);
    setState(() => _isSaving = false);
    if (!mounted) return;

    // Pop create screen first, then show share sheet from dashboard
    context.pop();
    // Small delay so dashboard is visible behind the share sheet
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) await ShareHelper.shareDebtRequest(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('নতুন হিসাব',
            style:
                TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type toggle
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _typeBtn(DebtType.receivable, 'আমি পাবো 💰',
                        AppColors.secondary),
                    _typeBtn(
                        DebtType.payable, 'আমি দেবো 💸', AppColors.danger),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              _sectionTitle('ব্যক্তির তথ্য'),
              const SizedBox(height: 12),

              // Name
              _label('নাম *'),
              _field(
                controller: _nameController,
                hint: 'e.g. Rakib Hasan',
                icon: Icons.person_outline_rounded,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'নাম দিন' : null,
              ),
              const SizedBox(height: 14),

              // Phone
              _label('মোবাইল নম্বর *'),
              _field(
                controller: _phoneController,
                hint: '01700000000',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'মোবাইল নম্বর দিন';
                  if (v.trim().length < 11) return 'সঠিক নম্বর দিন';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // bKash
              _label('bKash নম্বর (ঐচ্ছিক)'),
              _field(
                controller: _bkashController,
                hint: '01700000000',
                icon: Icons.account_balance_wallet_outlined,
                keyboardType: TextInputType.phone,
                iconColor: const Color(0xFFE2136E),
              ),
              const SizedBox(height: 14),

              // Nagad
              _label('Nagad নম্বর (ঐচ্ছিক)'),
              _field(
                controller: _nagadController,
                hint: '01700000000',
                icon: Icons.account_balance_wallet_outlined,
                keyboardType: TextInputType.phone,
                iconColor: const Color(0xFFF7941D),
              ),

              const SizedBox(height: 24),
              _sectionTitle('হিসাবের বিবরণ'),
              const SizedBox(height: 12),

              // Amount
              _label('পরিমাণ *'),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'পরিমাণ দিন';
                  if (double.tryParse(v) == null) return 'সংখ্যা দিন';
                  return null;
                },
                decoration: InputDecoration(
                  prefixText: '৳ ',
                  prefixStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary),
                  hintText: '0',
                  hintStyle: TextStyle(
                      color: AppColors.textSecondary.withOpacity(0.4),
                      fontSize: 22),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2)),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16),
                ),
              ),
              const SizedBox(height: 14),

              // Reason
              _label('কারণ (ঐচ্ছিক)'),
              _field(
                controller: _reasonController,
                hint: 'যেমন: রেস্টুরেন্ট, ঋণ, ভ্রমণ...',
                icon: Icons.notes_rounded,
              ),
              const SizedBox(height: 14),

              // Due date
              _label('শেষ তারিখ (ঐচ্ছিক)'),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 7)),
                    firstDate: DateTime.now(),
                    lastDate:
                        DateTime.now().add(const Duration(days: 365 * 5)),
                  );
                  if (date != null) setState(() => _dueDate = date);
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          color: _dueDate != null
                              ? AppColors.primary
                              : AppColors.textSecondary.withOpacity(0.6),
                          size: 20),
                      const SizedBox(width: 12),
                      Text(
                        _dueDate == null
                            ? 'তারিখ বেছে নিন'
                            : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                        style: TextStyle(
                          color: _dueDate == null
                              ? AppColors.textSecondary.withOpacity(0.55)
                              : AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: _dueDate != null
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 36),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : const Text('সংরক্ষণ করুন',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeBtn(DebtType t, String label, Color color) {
    final isActive = _type == t;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _type = t),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? color.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isActive ? color : AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.textPrimary)),
      );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    Color? iconColor,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 15,
          color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
            color: AppColors.textSecondary.withOpacity(0.55), fontSize: 14),
        prefixIcon: Icon(icon,
            color:
                iconColor ?? AppColors.textSecondary.withOpacity(0.6),
            size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.danger)),
      ),
    );
  }
}



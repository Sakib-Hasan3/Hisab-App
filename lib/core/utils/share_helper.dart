import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/colors.dart';
import '../models/debt_entry.dart';

class ShareHelper {
  /// Shows the in-app share bottom sheet (works on all platforms)
  static Future<void> shareDebtRequest(
    BuildContext context,
    DebtEntry entry,
  ) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ShareBottomSheet(entry: entry),
    );
  }

  /// Build WhatsApp URL for direct message
  static String whatsappUrl(DebtEntry entry) {
    final phone = entry.personPhone.replaceAll(RegExp(r'[^0-9]'), '');
    final bd = phone.startsWith('880')
        ? phone
        : '880${phone.replaceAll(RegExp(r'^0'), '')}';
    final msg = Uri.encodeComponent(buildMessage(entry));
    return 'https://wa.me/$bd?text=$msg';
  }

  /// Build SMS URL for direct SMS
  static String smsUrl(DebtEntry entry) {
    final phone = entry.personPhone.trim();
    final msg = Uri.encodeComponent(buildMessage(entry));
    return 'sms:$phone?body=$msg';
  }

  /// Compose the full message text
  static String buildMessage(DebtEntry entry) {
    final String amountStr = '৳${entry.amount.toStringAsFixed(0)}';
    final String link = entry.shareableLink;
    String msg = '';

    if (entry.type == DebtType.receivable) {
      msg = '${entry.personName}, আপনি আমার কাছ থেকে $amountStr নিয়েছিলেন';
      if (entry.reason?.isNotEmpty == true) msg += ' (${entry.reason})';
      msg += '।\n\n';
      if (entry.dueDate != null) {
        msg +=
            '⏰ শেষ তারিখ: ${entry.dueDate!.day}/${entry.dueDate!.month}/${entry.dueDate!.year}\n\n';
      }
      msg += '💳 পেমেন্ট করুন:\n';
      if (entry.bkashNumber?.isNotEmpty == true) {
        msg += '🔴 bKash: ${entry.bkashNumber}\n';
      }
      if (entry.nagadNumber?.isNotEmpty == true) {
        msg += '🟠 Nagad: ${entry.nagadNumber}\n';
      }
      msg += '\n🔗 বিস্তারিত ও কনফার্ম করুন:\n$link\n\n';
      msg += '— Hisab App দিয়ে পাঠানো হয়েছে';
    } else {
      msg = '${entry.personName}, আমি আপনার কাছ থেকে $amountStr নিয়েছিলাম';
      if (entry.reason?.isNotEmpty == true) msg += ' (${entry.reason})';
      msg += '। শীঘ্রই পরিশোধ করব।\n\n';
      if (entry.bkashNumber?.isNotEmpty == true) {
        msg += '🔴 আপনার bKash: ${entry.bkashNumber}\n';
      }
      if (entry.nagadNumber?.isNotEmpty == true) {
        msg += '🟠 আপনার Nagad: ${entry.nagadNumber}\n';
      }
      msg += '\n🔗 বিস্তারিত:\n$link\n\n';
      msg += '— Hisab App দিয়ে পাঠানো হয়েছে';
    }
    return msg;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Beautiful in-app share bottom sheet
// ─────────────────────────────────────────────────────────────────────────────
class _ShareBottomSheet extends StatefulWidget {
  final DebtEntry entry;
  const _ShareBottomSheet({required this.entry});

  @override
  State<_ShareBottomSheet> createState() => _ShareBottomSheetState();
}

class _ShareBottomSheetState extends State<_ShareBottomSheet> {
  String? _copiedLabel;

  void _copied(String label) {
    setState(() => _copiedLabel = label);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiedLabel = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final message = ShareHelper.buildMessage(entry);
    final isReceivable = entry.type == DebtType.receivable;
    final color = isReceivable ? AppColors.secondary : AppColors.danger;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Header
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.12),
                child: Text(
                  entry.personName.substring(0, 1).toUpperCase(),
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w800, fontSize: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.personName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(entry.personPhone,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '৳${entry.amount.toStringAsFixed(0)}',
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: 16),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Text(
            'বার্তা পাঠান',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppColors.textSecondary,
                letterSpacing: 0.4),
          ),
          const SizedBox(height: 12),

          // WhatsApp button
          _shareOption(
            icon: Icons.chat_rounded,
            iconColor: const Color(0xFF25D366),
            bgColor: const Color(0xFF25D366),
            label: 'WhatsApp এ পাঠান',
            subtitle: entry.personPhone,
            onTap: () async {
              Navigator.pop(context);
              final uri = Uri.parse(ShareHelper.whatsappUrl(entry));
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } else {
                // Fallback: copy message
                await Clipboard.setData(ClipboardData(text: message));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    _snackbar('WhatsApp খুলতে পারেনি। বার্তা কপি করা হয়েছে।'),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 10),

          // SMS button
          _shareOption(
            icon: Icons.sms_rounded,
            iconColor: AppColors.primary,
            bgColor: AppColors.primary,
            label: 'SMS পাঠান',
            subtitle: entry.personPhone,
            onTap: () async {
              Navigator.pop(context);
              final uri = Uri.parse(ShareHelper.smsUrl(entry));
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } else {
                await Clipboard.setData(ClipboardData(text: message));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    _snackbar('SMS খুলতে পারেনি। বার্তা কপি করা হয়েছে।'),
                  );
                }
              }
            },
          ),

          const SizedBox(height: 20),
          const Text(
            'অথবা কপি করুন',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppColors.textSecondary,
                letterSpacing: 0.4),
          ),
          const SizedBox(height: 12),

          // Message preview + copy
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Copy message
                    Expanded(
                      child: _copyBtn(
                        icon: Icons.copy_rounded,
                        label: _copiedLabel == 'msg'
                            ? '✓ কপি হয়েছে'
                            : 'বার্তা কপি',
                        done: _copiedLabel == 'msg',
                        onTap: () async {
                          await Clipboard.setData(
                              ClipboardData(text: message));
                          _copied('msg');
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Copy link
                    Expanded(
                      child: _copyBtn(
                        icon: Icons.link_rounded,
                        label: _copiedLabel == 'link'
                            ? '✓ কপি হয়েছে'
                            : 'লিংক কপি',
                        done: _copiedLabel == 'link',
                        onTap: () async {
                          await Clipboard.setData(
                              ClipboardData(text: entry.shareableLink));
                          _copied('link');
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shareOption({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: bgColor.withOpacity(0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: bgColor.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(subtitle,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: AppColors.textSecondary.withOpacity(0.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _copyBtn({
    required IconData icon,
    required String label,
    required bool done,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: done
              ? AppColors.secondary.withOpacity(0.1)
              : AppColors.primary.withOpacity(0.07),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              done ? Icons.check_rounded : icon,
              size: 16,
              color: done ? AppColors.secondary : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: done ? AppColors.secondary : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  SnackBar _snackbar(String msg) => SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );
}

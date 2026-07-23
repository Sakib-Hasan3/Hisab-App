import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/colors.dart';
import '../../core/models/debt_entry.dart';
import '../../core/providers/debt_provider.dart';
import '../../core/utils/share_helper.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(debtProvider.notifier);
    final allEntries = ref.watch(debtProvider);
    final receivables = allEntries
        .where((e) => e.type == DebtType.receivable)
        .toList();
    final payables = allEntries
        .where((e) => e.type == DebtType.payable)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 220,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            elevation: 0,
            title: const Text(
              'হিসাব',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: 1,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined,
                    color: Colors.white),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.person_outline_rounded,
                    color: Colors.white),
                onPressed: () {},
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildBalanceHeader(notifier),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.secondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                            'আমি পাবো (${receivables.where((e) => e.status != DebtStatus.paid).length})'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                            'আমি দেবো (${payables.where((e) => e.status != DebtStatus.paid).length})'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildDebtList(receivables, DebtType.receivable),
            _buildDebtList(payables, DebtType.payable),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/create-debt'),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'নতুন হিসাব',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
    );
  }

  Widget _buildBalanceHeader(DebtNotifier notifier) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'নেট ব্যালেন্স',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.8), fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                '৳ ${notifier.netBalance.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _headerStat(
                      label: 'আমি পাবো',
                      value: '৳${notifier.totalReceivable.toStringAsFixed(0)}',
                      icon: Icons.arrow_downward_rounded,
                      color: AppColors.secondary,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withOpacity(0.2),
                  ),
                  Expanded(
                    child: _headerStat(
                      label: 'আমি দেবো',
                      value: '৳${notifier.totalPayable.toStringAsFixed(0)}',
                      icon: Icons.arrow_upward_rounded,
                      color: const Color(0xFFFF8A80),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerStat({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.75), fontSize: 11)),
              Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDebtList(List<DebtEntry> entries, DebtType type) {
    final pending = entries.where((e) => e.status != DebtStatus.paid).toList();
    final paid = entries.where((e) => e.status == DebtStatus.paid).toList();

    if (entries.isEmpty) {
      return _buildEmptyState(type);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        if (pending.isNotEmpty) ...[
          ...pending.map((e) => _buildEntryCard(e)),
        ],
        if (paid.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text('পরিশোধিত',
                style: TextStyle(
                    color: AppColors.textSecondary.withOpacity(0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5)),
          ),
          ...paid.map((e) => _buildEntryCard(e, dimmed: true)),
        ],
      ],
    );
  }

  Widget _buildEmptyState(DebtType type) {
    final isReceivable = type == DebtType.receivable;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: (isReceivable ? AppColors.secondary : AppColors.danger)
                    .withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isReceivable
                    ? Icons.account_balance_wallet_outlined
                    : Icons.payments_outlined,
                size: 36,
                color: (isReceivable ? AppColors.secondary : AppColors.danger)
                    .withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isReceivable
                  ? 'কেউ আপনার কাছে টাকা নেয়নি'
                  : 'আপনি কারো কাছে টাকা দেননি',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              '"নতুন হিসাব" বাটনে ক্লিক করুন',
              style: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.6),
                  fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryCard(DebtEntry entry, {bool dimmed = false}) {
    final isReceivable = entry.type == DebtType.receivable;
    final color = isReceivable ? AppColors.secondary : AppColors.danger;
    final notifier = ref.read(debtProvider.notifier);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: dimmed ? Colors.white.withOpacity(0.7) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: dimmed
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showEntryDetails(entry),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    // Avatar
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: color.withOpacity(0.1),
                      child: Text(
                        entry.personName.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.personName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.phone_outlined,
                                  size: 12,
                                  color: AppColors.textSecondary
                                      .withOpacity(0.7)),
                              const SizedBox(width: 4),
                              Text(
                                entry.personPhone,
                                style: TextStyle(
                                  color:
                                      AppColors.textSecondary.withOpacity(0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          if (entry.reason?.isNotEmpty == true) ...[
                            const SizedBox(height: 2),
                            Text(
                              entry.reason!,
                              style: TextStyle(
                                color: AppColors.textSecondary.withOpacity(0.6),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${isReceivable ? '+' : '-'}৳${entry.remaining.toStringAsFixed(0)}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _statusBadge(entry.status),
                      ],
                    ),
                  ],
                ),

                // Action buttons
                if (entry.status != DebtStatus.paid) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // WhatsApp
                      _actionBtn(
                        icon: Icons.message_rounded,
                        label: 'Message',
                        color: const Color(0xFF25D366),
                        onTap: () async {
                          final url = ShareHelper.whatsappUrl(entry);
                          final uri = Uri.parse(url);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      // Share link
                      _actionBtn(
                        icon: Icons.link_rounded,
                        label: 'Share Link',
                        color: AppColors.primary,
                        onTap: () => ShareHelper.shareDebtRequest(context, entry),
                      ),
                      const SizedBox(width: 8),
                      // Mark paid
                      _actionBtn(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'Mark Paid',
                        color: AppColors.secondary,
                        onTap: () => _showMarkPaidDialog(entry),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(DebtStatus status) {
    final configs = {
      DebtStatus.pending: (AppColors.warning, 'বাকি'),
      DebtStatus.partial: (AppColors.primary, 'আংশিক'),
      DebtStatus.paid: (AppColors.secondary, 'পরিশোধিত'),
    };
    final (color, label) = configs[status]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(height: 3),
              Text(label,
                  style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  void _showEntryDetails(DebtEntry entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EntryDetailSheet(entry: entry),
    );
  }

  void _showMarkPaidDialog(DebtEntry entry) {
    final controller =
        TextEditingController(text: entry.remaining.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('পেমেন্ট রেকর্ড করুন',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'পরিমাণ (৳)',
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('বাদ দিন')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text) ?? 0;
              ref
                  .read(debtProvider.notifier)
                  .markPaid(entry.id, amount);
              Navigator.pop(ctx);
            },
            child: const Text('সংরক্ষণ করুন'),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Detail bottom sheet
// ────────────────────────────────────────────────────────────────────────────
class _EntryDetailSheet extends StatelessWidget {
  final DebtEntry entry;
  const _EntryDetailSheet({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isReceivable = entry.type == DebtType.receivable;
    final color = isReceivable ? AppColors.secondary : AppColors.danger;

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 24),
          CircleAvatar(
            radius: 32,
            backgroundColor: color.withOpacity(0.1),
            child: Text(
              entry.personName.substring(0, 1).toUpperCase(),
              style:
                  TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 24),
            ),
          ),
          const SizedBox(height: 12),
          Text(entry.personName,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(entry.personPhone,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 20),
          _row('পরিমাণ', '৳${entry.amount.toStringAsFixed(0)}',
              bold: true, color: color),
          if (entry.paidAmount > 0)
            _row('পরিশোধিত', '৳${entry.paidAmount.toStringAsFixed(0)}'),
          if (entry.remaining > 0 && entry.paidAmount > 0)
            _row('বাকি', '৳${entry.remaining.toStringAsFixed(0)}',
                bold: true),
          if (entry.reason?.isNotEmpty == true)
            _row('কারণ', entry.reason!),
          if (entry.bkashNumber?.isNotEmpty == true)
            _row('bKash', entry.bkashNumber!),
          if (entry.nagadNumber?.isNotEmpty == true)
            _row('Nagad', entry.nagadNumber!),
          if (entry.dueDate != null)
            _row('ডেডলাইন',
                '${entry.dueDate!.day}/${entry.dueDate!.month}/${entry.dueDate!.year}'),
          _row('শেয়ার লিংক', entry.shareableLink, small: true),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _row(String label, String value,
      {bool bold = false, Color? color, bool small = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                fontSize: small ? 12 : 14,
                color: color ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Pinned tab bar delegate
// ────────────────────────────────────────────────────────────────────────────
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height + 1;
  @override
  double get maxExtent => tabBar.preferredSize.height + 1;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [tabBar, const Divider(height: 1, thickness: 1)],
      ),
    );
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) => false;
}

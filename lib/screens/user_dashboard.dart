import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/qurban_provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  // Modal for deposit request
  void _showDepositRequestDialog(
    BuildContext context,
    String familyId,
    String defaultRt,
  ) {
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    bool isReceiptAttached = false;
    String selectedRt = defaultRt;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.upload_file, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  const Text('Konfirmasi Setoran Mandiri'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Silakan transfer manual ke rekening Masjid Al-Falah, lalu lampirkan konfirmasi/catatan transfer di bawah ini.',
                      style: TextStyle(color: AppTheme.textLight, fontSize: 12),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: selectedRt,
                      decoration: const InputDecoration(
                        labelText: 'Pilih RT',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'RT 01', child: Text('RT 01')),
                        DropdownMenuItem(value: 'RT 02', child: Text('RT 02')),
                        DropdownMenuItem(value: 'RT 03', child: Text('RT 03')),
                        DropdownMenuItem(value: 'RT 04', child: Text('RT 04')),
                        DropdownMenuItem(value: 'RT 05', child: Text('RT 05')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            selectedRt = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Setoran (Rp)',
                        prefixIcon: Icon(Icons.attach_money),
                        hintText: 'Contoh: 500000',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Transfer',
                        prefixIcon: Icon(Icons.notes),
                        hintText: 'Misal: Transfer Bank Syariah Id. H. Slamet',
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Receipt attachment simulator
                    InkWell(
                      onTap: () {
                        setState(() {
                          isReceiptAttached = !isReceiptAttached;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isReceiptAttached
                              ? AppTheme.success.withOpacity(0.08)
                              : AppTheme.secondary.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isReceiptAttached
                                ? AppTheme.success
                                : AppTheme.primary.withOpacity(0.15),
                            style: isReceiptAttached
                                ? BorderStyle.solid
                                : BorderStyle.none,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isReceiptAttached
                                  ? Icons.check_circle
                                  : Icons.cloud_upload_outlined,
                              color: isReceiptAttached
                                  ? AppTheme.success
                                  : AppTheme.primaryLight,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isReceiptAttached
                                  ? 'BUKTI TRANSFER TERPASANG'
                                  : 'MOCK: UNGGAH BUKTI TRANSFER',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isReceiptAttached
                                    ? AppTheme.success
                                    : AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: AppTheme.textLight),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final amt = double.tryParse(amountController.text.trim());
                    if (amt == null || amt <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Masukkan nominal setoran yang valid!'),
                          backgroundColor: AppTheme.danger,
                        ),
                      );
                      return;
                    }

                    Provider.of<QurbanProvider>(
                      context,
                      listen: false,
                    ).requestDeposit(
                      familyId: familyId,
                      amount: amt,
                      notes: notesController.text.trim().isEmpty
                          ? 'Setoran mandiri via aplikasi'
                          : notesController.text.trim(),
                      receiptBase64: isReceiptAttached
                          ? 'MOCK_ATTACHED_RECEIPT'
                          : null,
                      rt: selectedRt,
                    );

                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Setoran dikirim! Menunggu konfirmasi verifikasi admin masjid.',
                        ),
                        backgroundColor: AppTheme.pending,
                      ),
                    );
                  },
                  child: const Text('Kirim Setoran'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Modal to add family member
  void _showAddMemberDialog(
    BuildContext context,
    FamilyModel family,
    QurbanProvider provider,
  ) {
    final memberController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Anggota Keluarga'),
        content: TextField(
          controller: memberController,
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap Anggota',
            hintText: 'Misal: Fatimah (Anak)',
            prefixIcon: Icon(Icons.person),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppTheme.textLight),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = memberController.text.trim();
              if (newName.isEmpty) return;

              final updatedMembers = List<String>.from(family.members)
                ..add(newName);
              final updatedFamily = FamilyModel(
                id: family.id,
                headName: family.headName,
                phone: family.phone,
                members: updatedMembers,
                savingsTarget: family.savingsTarget,
                targetType: family.targetType,
                joinDate: family.joinDate,
              );

              provider.updateFamily(updatedFamily);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Anggota keluarga ditambahkan!'),
                  backgroundColor: AppTheme.success,
                ),
              );
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QurbanProvider>(
      builder: (context, provider, child) {
        final family = provider.currentFamily;
        if (family == null) {
          return const Scaffold(
            body: Center(child: Text('Keluarga tidak ditemukan')),
          );
        }

        final balance = provider.getFamilyBalance(family.id);
        final familyTxs = provider.transactions
            .where((t) => t.familyId == family.id)
            .toList();
        final daysLeft = provider.cutoffDate.difference(DateTime.now()).inDays;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppTheme.primary,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tabungan Qurban',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Keluarga ${family.headName}',
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () => provider.logout(),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // LARGE HERO SAVINGS PROGRESS WHEEL
                _buildSavingsWheelCard(context, family, balance, daysLeft),
                const SizedBox(height: 16),

                // DEPOSIT & ACTION HUB BUTTONS
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _showDepositRequestDialog(
                          context,
                          family.id,
                          family.rt,
                        ),
                        icon: const Icon(Icons.payment, size: 20),
                        label: const Text(
                          'Konfirmasi Setoran Baru',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ANNOUNCEMENT LISTING
                if (provider.announcements.isNotEmpty) ...[
                  _buildAnnouncementsCard(provider.announcements),
                  const SizedBox(height: 16),
                ],

                // FAMILY LIST CARD
                _buildFamilyRosterCard(context, family, provider),
                const SizedBox(height: 16),

                // TRANSACTION HISTORY
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Histori Transaksi Keluarga',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      '${familyTxs.length} Transaksi',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (familyTxs.isEmpty)
                  _buildEmptyTransactionCard()
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: familyTxs.length,
                    separatorBuilder: (c, i) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final tx = familyTxs[idx];
                      return _buildUserTransactionTile(tx);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Circular Savings Tracker
  Widget _buildSavingsWheelCard(
    BuildContext context,
    FamilyModel family,
    double balance,
    int daysLeft,
  ) {
    final double pct = (balance / family.savingsTarget).clamp(0.0, 1.0);
    final double remaining = (family.savingsTarget - balance).clamp(
      0.0,
      family.savingsTarget,
    );
    final bool isLunas = balance >= family.savingsTarget;

    return Container(
      decoration: AppTheme.cardDecoration(hasShadow: true, borderOpacity: 0.1),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Row countdown top
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Target: ${family.targetType}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppTheme.accentDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: daysLeft > 0
                      ? AppTheme.secondary
                      : AppTheme.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  daysLeft > 0 ? '$daysLeft Hari Lagi' : 'Batas Waktu Habis',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    color: daysLeft > 0 ? AppTheme.primary : AppTheme.danger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Central circular progress graphic
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 150,
                width: 150,
                child: CircularProgressIndicator(
                  value: pct,
                  strokeWidth: 14,
                  backgroundColor: AppTheme.secondary,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isLunas ? AppTheme.success : AppTheme.primary,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(pct * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: isLunas ? AppTheme.success : AppTheme.primary,
                    ),
                  ),
                  Text(
                    isLunas ? 'Lunas!' : 'Terbayar',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textLight,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),

          // Ledgers
          Row(
            children: [
              Expanded(
                child: _buildFinancialLedgerItem(
                  label: 'Sudah Disetor',
                  amount: balance,
                  color: AppTheme.primary,
                ),
              ),
              Container(
                height: 30,
                width: 1,
                color: AppTheme.primary.withOpacity(0.15),
              ),
              Expanded(
                child: _buildFinancialLedgerItem(
                  label: 'Sisa Target',
                  amount: remaining,
                  color: isLunas ? AppTheme.success : AppTheme.accentDark,
                  isItalic: remaining > 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialLedgerItem({
    required String label,
    required double amount,
    required Color color,
    bool isItalic = false,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
        ),
        const SizedBox(height: 4),
        Text(
          AppTheme.formatCurrency(amount),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: color,
            fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ],
    );
  }

  // Mosque Announcements Board
  Widget _buildAnnouncementsCard(List<AnnouncementModel> anns) {
    // Show top announcement
    final topAnn = anns.first;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withOpacity(0.06),
            AppTheme.primary.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withOpacity(0.1), width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.campaign_outlined,
                color: AppTheme.accent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Pengumuman Masjid Al-Falah',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            topAnn.title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            topAnn.content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textLight,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // Family roster display card
  Widget _buildFamilyRosterCard(
    BuildContext context,
    FamilyModel family,
    QurbanProvider provider,
  ) {
    return Container(
      decoration: AppTheme.cardDecoration(hasShadow: false, borderOpacity: 0.1),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.family_restroom,
                    color: AppTheme.primaryLight,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Anggota Terdaftar (${family.members.length} Orang)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.add, color: AppTheme.primary, size: 18),
                onPressed: () =>
                    _showAddMemberDialog(context, family, provider),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(
                  Icons.star,
                  color: AppTheme.accent,
                  size: 12,
                ),
                label: Text('${family.headName} (Kepala)'),
                labelStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
                backgroundColor: AppTheme.secondary,
                side: BorderSide.none,
              ),
              Chip(
                avatar: const Icon(
                  Icons.location_on,
                  color: AppTheme.primary,
                  size: 12,
                ),
                label: Text(family.rt),
                labelStyle: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textDark,
                ),
                backgroundColor: AppTheme.background,
                side: BorderSide.none,
              ),
              ...family.members.map((m) {
                return Chip(
                  avatar: const Icon(
                    Icons.person,
                    color: AppTheme.primary,
                    size: 12,
                  ),
                  label: Text(m),
                  labelStyle: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textDark,
                  ),
                  backgroundColor: AppTheme.background,
                  side: BorderSide.none,
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  // Visual Transaction tile per transaction
  Widget _buildUserTransactionTile(TransactionModel tx) {
    Color bg = AppTheme.secondary;
    Color fg = AppTheme.primary;
    String prefix = '';
    String label = 'Disetujui';
    IconData icon = Icons.check_circle_outline;

    if (tx.status == 'Pending') {
      bg = AppTheme.pending.withOpacity(0.1);
      fg = AppTheme.pending;
      label = 'Pending Verifikasi';
      icon = Icons.hourglass_empty;
    } else if (tx.status == 'Rejected') {
      bg = AppTheme.danger.withOpacity(0.1);
      fg = AppTheme.danger;
      label = 'Ditolak';
      icon = Icons.cancel_outlined;
    }

    if (tx.type == 'Setoran') {
      prefix = '+ ';
      if (tx.status == 'Approved') {
        bg = AppTheme.success.withOpacity(0.1);
        fg = AppTheme.success;
      }
    } else {
      prefix = '- ';
      bg = Colors.grey.shade100;
      fg = Colors.black87;
      label = 'Penarikan';
      icon = Icons.remove_circle_outline;
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 14, color: fg),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        color: fg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tx.notes,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppTheme.textDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${tx.rt} • ${AppTheme.formatDateShort(tx.date)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$prefix${AppTheme.formatCurrency(tx.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTransactionCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: AppTheme.cardDecoration(
        hasShadow: false,
        borderOpacity: 0.08,
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.history, size: 36, color: AppTheme.textLight),
            SizedBox(height: 8),
            Text(
              'Belum Ada Riwayat Tabungan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
                fontSize: 13,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Silakan hubungi admin masjid atau klik tombol di atas untuk menyetor tabungan.',
              style: TextStyle(color: AppTheme.textLight, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

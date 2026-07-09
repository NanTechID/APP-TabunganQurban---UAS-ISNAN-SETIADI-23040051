import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/qurban_provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import 'report_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // DIALOG: Add new family
  void _showAddFamilyDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final membersController = TextEditingController();
    String selectedTargetType = '1/7 Sapi';
    String selectedRt = 'RT 01';
    double savingsTarget = 3500000;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.person_add, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  const Text('Daftarkan Keluarga Baru'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Kepala Keluarga',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'No. Handphone',
                        prefixIcon: Icon(Icons.phone),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: membersController,
                      decoration: const InputDecoration(
                        labelText: 'Anggota Keluarga (Pisahkan koma)',
                        hintText: 'Istri, Anak 1, Anak 2',
                        prefixIcon: Icon(Icons.family_restroom),
                      ),
                    ),
                    const SizedBox(height: 12),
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
                    DropdownButtonFormField<String>(
                      initialValue: selectedTargetType,
                      decoration: const InputDecoration(
                        labelText: 'Target Hewan Qurban',
                        prefixIcon: Icon(Icons.pets),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Kambing',
                          child: Text('Kambing (Rp 3.500.000)'),
                        ),
                        DropdownMenuItem(
                          value: '1/7 Sapi',
                          child: Text('1/7 Sapi (Rp 3.500.000)'),
                        ),
                        DropdownMenuItem(
                          value: 'Sapi Utuh',
                          child: Text('Sapi Utuh (Rp 24.500.000)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            selectedTargetType = val;
                            savingsTarget = val == 'Sapi Utuh'
                                ? 24500000
                                : 3500000;
                          });
                        }
                      },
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
                    if (nameController.text.trim().isEmpty ||
                        phoneController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Nama dan No. HP wajib diisi!'),
                          backgroundColor: AppTheme.danger,
                        ),
                      );
                      return;
                    }

                    final listMembers = membersController.text
                        .split(',')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();

                    final newFamily = FamilyModel(
                      id: 'FAM_${DateTime.now().millisecondsSinceEpoch}',
                      headName: nameController.text.trim(),
                      phone: phoneController.text.trim(),
                      members: listMembers,
                      savingsTarget: savingsTarget,
                      targetType: selectedTargetType,
                      joinDate: DateTime.now(),
                      rt: selectedRt,
                    );

                    Provider.of<QurbanProvider>(
                      context,
                      listen: false,
                    ).addFamily(newFamily);
                    Navigator.pop(ctx);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pendaftaran Keluarga Berhasil!'),
                        backgroundColor: AppTheme.success,
                      ),
                    );
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // DIALOG: Direct Transaction (Setoran/Penarikan Admin Override)
  void _showTransactionDialog(
    BuildContext context, {
    FamilyModel? preSelectedFamily,
  }) {
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    FamilyModel? selectedFamily = preSelectedFamily;
    String type = 'Setoran'; // Setoran or Penarikan

    showDialog(
      context: context,
      builder: (ctx) {
        return Consumer<QurbanProvider>(
          builder: (context, provider, child) {
            final familyDropdownItems = provider.families.map((fam) {
              return DropdownMenuItem<FamilyModel>(
                value: fam,
                child: Text(fam.headName),
              );
            }).toList();

            if (selectedFamily == null && provider.families.isNotEmpty) {
              selectedFamily = provider.families.first;
            }

            return StatefulBuilder(
              builder: (context, setState) {
                return AlertDialog(
                  title: Row(
                    children: [
                      const Icon(Icons.add_card, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      const Text('Catat Transaksi Manual'),
                    ],
                  ),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<FamilyModel>(
                          initialValue: selectedFamily,
                          decoration: const InputDecoration(
                            labelText: 'Pilih Kepala Keluarga',
                            prefixIcon: Icon(Icons.person),
                          ),
                          items: familyDropdownItems,
                          onChanged: (val) {
                            setState(() {
                              selectedFamily = val;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: type,
                          decoration: const InputDecoration(
                            labelText: 'Jenis Transaksi',
                            prefixIcon: Icon(Icons.swap_horiz),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Setoran',
                              child: Text('Setoran (Credit)'),
                            ),
                            DropdownMenuItem(
                              value: 'Penarikan',
                              child: Text('Penarikan (Debit)'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                type = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Jumlah Uang (Rp)',
                            prefixIcon: Icon(Icons.attach_money),
                            hintText: 'Contoh: 1000000',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: notesController,
                          decoration: const InputDecoration(
                            labelText: 'Keterangan',
                            prefixIcon: Icon(Icons.notes),
                            hintText: 'Contoh: Setoran tunai bulanan',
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
                        if (selectedFamily == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Silakan pilih keluarga!'),
                              backgroundColor: AppTheme.danger,
                            ),
                          );
                          return;
                        }

                        final amt = double.tryParse(
                          amountController.text.trim(),
                        );
                        if (amt == null || amt <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Masukkan jumlah uang yang valid!'),
                              backgroundColor: AppTheme.danger,
                            ),
                          );
                          return;
                        }

                        final tx = TransactionModel(
                          id: 'TX_${DateTime.now().millisecondsSinceEpoch}',
                          familyId: selectedFamily!.id,
                          familyName: selectedFamily!.headName,
                          type: type,
                          amount: amt,
                          date: DateTime.now(),
                          status: 'Approved',
                          notes: notesController.text.trim().isEmpty
                              ? (type == 'Setoran'
                                    ? 'Setoran manual admin'
                                    : 'Penarikan manual admin')
                              : notesController.text.trim(),
                        );

                        provider.addTransaction(tx);
                        Navigator.pop(ctx);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Transaksi $type berhasil dicatat!'),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                      },
                      child: const Text('Catat'),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  // DIALOG: Cut-off configuration settings
  void _showCutoffDialog(BuildContext context, QurbanProvider provider) {
    DateTime selectedDate = provider.cutoffDate;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.date_range, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  const Text('Konfigurasi Batas Periode'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Batas akhir cutoff setoran qurban menentukan sisa hari hitung mundur bagi jamaah untuk melunasi tabungannya.',
                    style: TextStyle(color: AppTheme.textLight, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: AppTheme.primary.withOpacity(0.15),
                      ),
                    ),
                    tileColor: AppTheme.secondary.withOpacity(0.3),
                    title: const Text(
                      'Tanggal Cutoff Terpilih',
                      style: TextStyle(fontSize: 12, color: AppTheme.textLight),
                    ),
                    subtitle: Text(
                      AppTheme.formatDate(selectedDate),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.calendar_month,
                        color: AppTheme.accent,
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (picked != null) {
                          setState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                    ),
                  ),
                ],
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
                    provider.updateCutoffDate(selectedDate);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tanggal Cutoff Berhasil Diperbarui!'),
                        backgroundColor: AppTheme.success,
                      ),
                    );
                  },
                  child: const Text('Perbarui'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QurbanProvider>(
      builder: (context, provider, child) {
        final filteredFamilies = provider.families.where((fam) {
          final query = _searchQuery.toLowerCase();
          return fam.headName.toLowerCase().contains(query) ||
              fam.phone.contains(query) ||
              fam.targetType.toLowerCase().contains(query);
        }).toList();

        final pendingTxs = provider.transactions
            .where((t) => t.status == 'Pending')
            .toList();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppTheme.primary,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.mosque,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Dashboard Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.history, color: Colors.white),
                tooltip: 'Riwayat & Laporan',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReportScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                tooltip: 'Logout',
                onPressed: () => provider.logout(),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // METRICS GRID CARD
                _buildMetricsGrid(provider),
                const SizedBox(height: 16),

                // PENDING APPROVAL VERIFICATION QUEUE (Shown only if there are items)
                if (pendingTxs.isNotEmpty) ...[
                  _buildPendingQueueCard(context, pendingTxs, provider),
                  const SizedBox(height: 16),
                ],

                // CORE OPERATIONS PANEL
                _buildOperationsPanel(context, provider),
                const SizedBox(height: 16),

                // FAMILY DIRECTORY SEARCH BAR
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Cari nama kepala keluarga, no. HP...',
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppTheme.primaryLight,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: AppTheme.textLight,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => _showAddFamilyDialog(context),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        backgroundColor: AppTheme.primaryLight,
                      ),
                      icon: const Icon(Icons.person_add, size: 18),
                      label: const Text(
                        'Daftar KK',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // FAMILIES LIST VIEW
                Text(
                  'Daftar Keluarga Jamaah (${filteredFamilies.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 8),

                if (filteredFamilies.isEmpty)
                  _buildEmptyStateCard()
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredFamilies.length,
                    separatorBuilder: (c, i) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      final fam = filteredFamilies[index];
                      final balance = provider.getFamilyBalance(fam.id);
                      return _buildFamilyProgressCard(
                        context,
                        fam,
                        balance,
                        provider,
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Dashboard top metrics card
  Widget _buildMetricsGrid(QurbanProvider provider) {
    return Container(
      decoration: AppTheme.cardDecoration(hasShadow: true, borderOpacity: 0.15),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.analytics_outlined,
                color: AppTheme.accent,
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                'Akumulasi Tabungan Qurban',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            AppTheme.formatCurrency(provider.totalSavingsOverall),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppTheme.primary,
              letterSpacing: 0.5,
            ),
          ),
          const Divider(height: 24),

          // Sub metrics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMiniMetric(
                icon: Icons.people_alt,
                label: 'Jamaah KK',
                value: '${provider.countActiveFamilies} KK',
              ),
              _buildMiniMetric(
                icon: Icons.pets,
                label: 'Estimasi Hewan',
                value:
                    '${provider.estimatedGoatCount} Kambing / ${provider.estimatedCowShareCount} Sapi Share',
              ),
              _buildMiniMetric(
                icon: Icons.pending_actions,
                label: 'Antrean Setor',
                value: '${provider.countPendingTransactions} Verif',
                valueColor: provider.countPendingTransactions > 0
                    ? AppTheme.pending
                    : AppTheme.textDark,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMetric({
    required IconData icon,
    required String label,
    required String value,
    Color valueColor = AppTheme.textDark,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryLight.withOpacity(0.8), size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textLight, fontSize: 10),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  // Visual Verification Queue Widget
  Widget _buildPendingQueueCard(
    BuildContext context,
    List<TransactionModel> pendingTxs,
    QurbanProvider provider,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.amber.shade50.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.pending.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.pending_actions,
                color: AppTheme.pending,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Antrean Verifikasi Tabungan (${pendingTxs.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppTheme.pending,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pendingTxs.length,
            separatorBuilder: (c, i) => const Divider(),
            itemBuilder: (ctx, idx) {
              final tx = pendingTxs[idx];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tx.familyName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      Text(
                        AppTheme.formatCurrency(tx.amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.notes,
                        size: 14,
                        color: AppTheme.textLight,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          tx.notes,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () {
                          // Simple Direct Rejection
                          provider.rejectTransaction(tx.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Setoran Ditolak!'),
                              backgroundColor: AppTheme.danger,
                            ),
                          );
                        },
                        icon: const Icon(Icons.cancel, size: 16),
                        label: const Text(
                          'Tolak',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.success,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          provider.approveTransaction(tx.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Setoran Disetujui!'),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.check_circle,
                          size: 14,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Setujui',
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // Interactive configurations & operations card
  Widget _buildOperationsPanel(BuildContext context, QurbanProvider provider) {
    // Days countdown
    final diff = provider.cutoffDate.difference(DateTime.now()).inDays;
    return Container(
      decoration: AppTheme.cardDecoration(color: AppTheme.primary, radius: 16),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.calendar_month, color: AppTheme.accent, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Batas Cut-off Periode 1447 H',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(
                  Icons.settings,
                  color: AppTheme.accent,
                  size: 18,
                ),
                onPressed: () => _showCutoffDialog(context, provider),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppTheme.formatDate(provider.cutoffDate),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  diff > 0 ? '$diff Hari Lagi' : 'Periode Berakhir',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 20),

          // Quick transaction button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: AppTheme.textDark,
              ),
              onPressed: () => _showTransactionDialog(context),
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Catat Transaksi Manual'),
            ),
          ),
        ],
      ),
    );
  }

  // Visual card indicating savings progress per family
  Widget _buildFamilyProgressCard(
    BuildContext context,
    FamilyModel family,
    double currentBalance,
    QurbanProvider provider,
  ) {
    final double pct = (currentBalance / family.savingsTarget).clamp(0.0, 1.0);
    final bool isLunas = currentBalance >= family.savingsTarget;

    return Container(
      decoration: AppTheme.cardDecoration(hasShadow: false, borderOpacity: 0.1),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            family.headName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppTheme.primary.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            family.rt,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primary,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'No. HP: ${family.phone} • ${family.members.length} Anggota',
                      style: const TextStyle(
                        color: AppTheme.textLight,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _buildTargetBadge(family.targetType, isLunas),
            ],
          ),

          const Divider(height: 24),

          // Progress bar indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Saldo Tabungan: ${AppTheme.formatCurrency(currentBalance)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: AppTheme.primary,
                ),
              ),
              Text(
                '${(pct * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: AppTheme.accentDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 10,
              backgroundColor: AppTheme.secondary,
              valueColor: AlwaysStoppedAnimation<Color>(
                isLunas ? AppTheme.success : AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Target: ${AppTheme.formatCurrency(family.savingsTarget)}',
            style: const TextStyle(fontSize: 10, color: AppTheme.textLight),
          ),

          const SizedBox(height: 12),

          // Action Buttons per card
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppTheme.danger,
                  size: 20,
                ),
                tooltip: 'Hapus Keluarga',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Hapus Keluarga'),
                      content: Text(
                        'Apakah Anda yakin ingin menghapus keluarga ${family.headName} dan semua riwayat setorannya?',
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
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.danger,
                          ),
                          onPressed: () {
                            provider.deleteFamily(family.id);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Keluarga berhasil dihapus!'),
                                backgroundColor: AppTheme.danger,
                              ),
                            );
                          },
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondary,
                  foregroundColor: AppTheme.primary,
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () =>
                    _showTransactionDialog(context, preSelectedFamily: family),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('Catat Uang', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTargetBadge(String type, bool isLunas) {
    Color bg = AppTheme.secondary;
    Color fg = AppTheme.primary;

    if (isLunas) {
      bg = AppTheme.success.withOpacity(0.15);
      fg = AppTheme.success;
    } else if (type == 'Sapi Utuh') {
      bg = AppTheme.primary.withOpacity(0.1);
      fg = AppTheme.primary;
    } else {
      bg = AppTheme.accent.withOpacity(0.15);
      fg = AppTheme.accentDark;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isLunas ? Icons.check_circle : Icons.pets, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            isLunas ? 'LUNAS ($type)' : type,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: AppTheme.cardDecoration(hasShadow: false, borderOpacity: 0.1),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.search_off, size: 48, color: AppTheme.textLight),
            SizedBox(height: 12),
            Text(
              'Pencarian Tidak Ditemukan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Coba cari dengan kata kunci nama kepala keluarga atau no. HP yang terdaftar.',
              style: TextStyle(color: AppTheme.textLight, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

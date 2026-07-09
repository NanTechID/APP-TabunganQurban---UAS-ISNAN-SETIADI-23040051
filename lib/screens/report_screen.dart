import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/qurban_provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String _selectedTypeFilter = 'Semua'; // Semua, Setoran, Penarikan
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Simulated export CSV
  void _simulateCSVExport(BuildContext context, List<TransactionModel> txs) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return FutureBuilder(
          future: Future.delayed(const Duration(seconds: 2)),
          builder: (c, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppTheme.primary),
                    SizedBox(height: 16),
                    Text('Mengompilasi data & mengekspor laporan...', style: TextStyle(color: AppTheme.textDark)),
                  ],
                ),
              );
            }
            
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppTheme.success),
                  const SizedBox(width: 8),
                  const Text('Ekspor Berhasil'),
                ],
              ),
              content: const Text(
                'Laporan Tabungan Uang Qurban Al-Falah berhasil disimpan ke folder penyimpanan dengan format:\n\n📁 qurban_savings_report_1447H.csv',
                style: TextStyle(color: AppTheme.textDark, height: 1.4),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tutup'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Simulated Print layout
  void _simulatePrint(BuildContext context, List<TransactionModel> txs) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.print, color: AppTheme.primary),
            const SizedBox(width: 8),
            const Text('Pratinjau Cetak Laporan'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: PointingDeviceCustomizer.crossAxisAlignment,
            children: [
              const Text(
                'Mempersiapkan layout cetak laporan ke kertas A4 / Letter. Printer Sistem Terdeteksi.',
                style: TextStyle(color: AppTheme.textLight, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.15)),
                ),
                child: Column(
                  children: [
                    const Text(
                      'LAPORAN TABUNGAN MASJID AL-FALAH',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: AppTheme.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total Baris Data: ${txs.length} Transaksi',
                      style: const TextStyle(fontSize: 8, color: AppTheme.textLight),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Saldo Kas Qurban:', style: TextStyle(fontSize: 8, color: AppTheme.textDark)),
                        Text(
                          AppTheme.formatCurrency(
                            txs.where((t) => t.status == 'Approved').fold(0.0, (sum, t) => t.type == 'Setoran' ? sum + t.amount : sum - t.amount)
                          ),
                          style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppTheme.success),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppTheme.textLight)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Laporan dikirim ke antrean print fisik printer...'), backgroundColor: AppTheme.success),
              );
            },
            child: const Text('Cetak Sekarang'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QurbanProvider>(
      builder: (context, provider, child) {
        // Compile filtered list
        final filteredTxs = provider.transactions.where((tx) {
          final matchesSearch = tx.familyName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              tx.notes.toLowerCase().contains(_searchQuery.toLowerCase());
          
          final matchesType = _selectedTypeFilter == 'Semua' || tx.type == _selectedTypeFilter;
          
          return matchesSearch && matchesType;
        }).toList();

        final totalApprovedSavings = filteredTxs
            .where((t) => t.status == 'Approved')
            .fold(0.0, (sum, t) => t.type == 'Setoran' ? sum + t.amount : sum - t.amount);

        final totalPendingSavings = filteredTxs
            .where((t) => t.status == 'Pending')
            .fold(0.0, (sum, t) => sum + t.amount);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            title: const Text(
              'Laporan & Rekap Keuangan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          body: Column(
            children: [
              // STATIC RECAP METRIC BAR
              Container(
                color: AppTheme.primary,
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Akumulasi Bersih (Kas)', style: TextStyle(fontSize: 11, color: AppTheme.textLight)),
                            const SizedBox(height: 4),
                            Text(
                              AppTheme.formatCurrency(totalApprovedSavings),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primary),
                            ),
                          ],
                        ),
                      ),
                      Container(height: 35, width: 1, color: AppTheme.primary.withOpacity(0.15)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tabungan Pending', style: TextStyle(fontSize: 11, color: AppTheme.textLight)),
                            const SizedBox(height: 4),
                            Text(
                              AppTheme.formatCurrency(totalPendingSavings),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.pending),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // FILTER HUB & SEARCH HUB
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari riwayat keluarga, catatan...',
                        prefixIcon: const Icon(Icons.search, color: AppTheme.primary),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: AppTheme.textLight),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    
                    // Transaction Type Filters
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildFilterChip('Semua'),
                        _buildFilterChip('Setoran'),
                        _buildFilterChip('Penarikan'),
                      ],
                    ),
                  ],
                ),
              ),

              // TRANSACTION ROWS DIRECTORY
              Expanded(
                child: filteredTxs.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.feed_outlined, size: 48, color: AppTheme.textLight),
                            SizedBox(height: 8),
                            Text('Belum ada data transaksi pencarian ini.', style: TextStyle(color: AppTheme.textLight)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredTxs.length,
                        itemBuilder: (ctx, index) {
                          final tx = filteredTxs[index];
                          return _buildDetailedReportTile(tx);
                        },
                      ),
              ),
              
              // PRINT & CSV EXPORT FOOTER BAR
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: AppTheme.primary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _simulatePrint(context, filteredTxs),
                        icon: const Icon(Icons.print, color: AppTheme.primary, size: 18),
                        label: const Text('Cetak PDF', style: TextStyle(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _simulateCSVExport(context, filteredTxs),
                        icon: const Icon(Icons.download_for_offline_outlined, size: 18),
                        label: const Text('Ekspor Excel/CSV', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String type) {
    final bool isSelected = _selectedTypeFilter == type;
    return ChoiceChip(
      label: Text(
        type == 'Semua' ? 'Semua Transaksi' : type,
        style: TextStyle(
          color: isSelected ? Colors.white : AppTheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
      selected: isSelected,
      selectedColor: AppTheme.primary,
      backgroundColor: AppTheme.secondary.withOpacity(0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppTheme.primary.withOpacity(0.15)),
      ),
      showCheckmark: false,
      onSelected: (val) {
        if (val) {
          setState(() {
            _selectedTypeFilter = type;
          });
        }
      },
    );
  }

  // Visual row representation
  Widget _buildDetailedReportTile(TransactionModel tx) {
    Color statusColor = AppTheme.success;
    String statusStr = 'Disetujui';
    IconData iconData = Icons.arrow_upward;

    if (tx.status == 'Pending') {
      statusColor = AppTheme.pending;
      statusStr = 'Pending';
      iconData = Icons.hourglass_bottom;
    } else if (tx.status == 'Rejected') {
      statusColor = AppTheme.danger;
      statusStr = 'Ditolak';
      iconData = Icons.cancel;
    }

    if (tx.type == 'Penarikan') {
      statusColor = Colors.black87;
      statusStr = 'Penarikan';
      iconData = Icons.arrow_downward;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withOpacity(0.08)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Circular status badge
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(iconData, size: 16, color: statusColor),
          ),
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tx.familyName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark),
                    ),
                    Text(
                      '${tx.type == 'Setoran' ? '+' : '-'} ${AppTheme.formatCurrency(tx.amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: tx.type == 'Setoran' ? AppTheme.success : AppTheme.danger,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        tx.notes,
                        style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusStr,
                        style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  AppTheme.formatDateShort(tx.date),
                  style: const TextStyle(fontSize: 9, color: AppTheme.textLight),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PointingDeviceCustomizer {
  static const CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.stretch;
}

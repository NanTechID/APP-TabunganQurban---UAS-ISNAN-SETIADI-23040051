import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class QurbanProvider with ChangeNotifier {
  List<FamilyModel> _families = [];
  List<TransactionModel> _transactions = [];
  List<AnnouncementModel> _announcements = [];

  // Auth Session State
  bool _isLoggedIn = false;
  bool _isAdmin = false;
  FamilyModel? _currentFamily; // Holds family info if logged in as family

  // Cut-off settings
  DateTime _cutoffDate = DateTime.now().add(
    const Duration(days: 60),
  ); // Default 2 months from now

  // Getters
  List<FamilyModel> get families => _families;
  List<TransactionModel> get transactions => _transactions;
  List<AnnouncementModel> get announcements => _announcements;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _isAdmin;
  FamilyModel? get currentFamily => _currentFamily;
  DateTime get cutoffDate => _cutoffDate;

  // Constructor
  QurbanProvider() {
    _loadFromPrefs();
  }

  // Double-role Login routines
  void loginAsAdmin() {
    _isLoggedIn = true;
    _isAdmin = true;
    _currentFamily = null;
    notifyListeners();
  }

  bool loginAsFamily(String phoneOrId) {
    // Lookup by ID first, then phone number
    final fam = _families.firstWhere(
      (f) => f.id == phoneOrId || f.phone == phoneOrId,
      orElse: () => _families.firstWhere(
        (f) => f.headName.toLowerCase().contains(phoneOrId.toLowerCase()),
        orElse: () => FamilyModel(
          id: '',
          headName: '',
          phone: '',
          members: [],
          savingsTarget: 0,
          targetType: '',
          joinDate: DateTime.now(),
          rt: 'RT 01',
        ),
      ),
    );

    if (fam.id.isNotEmpty) {
      _isLoggedIn = true;
      _isAdmin = false;
      _currentFamily = fam;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _isLoggedIn = false;
    _isAdmin = false;
    _currentFamily = null;
    notifyListeners();
  }

  // Get total savings overall (Approved only)
  double get totalSavingsOverall {
    return _transactions
        .where((t) => t.status == 'Approved')
        .fold(
          0.0,
          (sum, t) => t.type == 'Setoran' ? sum + t.amount : sum - t.amount,
        );
  }

  // Get savings for a specific family
  double getFamilyBalance(String familyId) {
    return _transactions
        .where((t) => t.familyId == familyId && t.status == 'Approved')
        .fold(
          0.0,
          (sum, t) => t.type == 'Setoran' ? sum + t.amount : sum - t.amount,
        );
  }

  // Target count statistics
  int get countActiveFamilies => _families.length;

  int get countPendingTransactions =>
      _transactions.where((t) => t.status == 'Pending').length;

  int get estimatedCowShareCount {
    // Total number of 1/7 cow share targets
    return _families.where((f) => f.targetType == '1/7 Sapi').length;
  }

  int get estimatedCowCount {
    return _families.where((f) => f.targetType == 'Sapi Utuh').length;
  }

  int get estimatedGoatCount {
    return _families.where((f) => f.targetType == 'Kambing').length;
  }

  // Add Family
  Future<void> addFamily(FamilyModel family) async {
    _families.add(family);
    await _saveToPrefs();
    notifyListeners();
    try {
      await Supabase.instance.client.from('families').insert({
        'id': family.id,
        'head_name': family.headName,
        'phone': family.phone,
        'members': family.members,
        'savings_target': family.savingsTarget,
        'target_type': family.targetType,
        'rt': family.rt,
        'join_date': family.joinDate.toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to add family to Supabase: $e');
    }
  }

  // Update Family
  Future<void> updateFamily(FamilyModel updatedFamily) async {
    final index = _families.indexWhere((f) => f.id == updatedFamily.id);
    if (index != -1) {
      _families[index] = updatedFamily;
      // Also update session if it is current family
      if (_currentFamily?.id == updatedFamily.id) {
        _currentFamily = updatedFamily;
      }
      await _saveToPrefs();
      notifyListeners();
      try {
        await Supabase.instance.client.from('families').update({
          'head_name': updatedFamily.headName,
          'phone': updatedFamily.phone,
          'members': updatedFamily.members,
          'savings_target': updatedFamily.savingsTarget,
          'target_type': updatedFamily.targetType,
          'rt': updatedFamily.rt,
        }).eq('id', updatedFamily.id);
      } catch (e) {
        debugPrint('Failed to update family in Supabase: $e');
      }
    }
  }

  // Delete Family
  Future<void> deleteFamily(String id) async {
    _families.removeWhere((f) => f.id == id);
    _transactions.removeWhere((t) => t.familyId == id);
    await _saveToPrefs();
    notifyListeners();
    try {
      await Supabase.instance.client.from('families').delete().eq('id', id);
    } catch (e) {
      debugPrint('Failed to delete family in Supabase: $e');
    }
  }

  // Record direct transaction by Admin (Auto-Approved)
  Future<void> addTransaction(TransactionModel tx) async {
    _transactions.insert(0, tx);
    await _saveToPrefs();
    notifyListeners();
    try {
      await Supabase.instance.client.from('transactions').insert({
        'id': tx.id,
        'family_id': tx.familyId,
        'family_name': tx.familyName,
        'type': tx.type,
        'amount': tx.amount,
        'date': tx.date.toIso8601String(),
        'status': tx.status,
        'notes': tx.notes,
        'receipt_image': tx.receiptImage,
        'rt': tx.rt,
      });
    } catch (e) {
      debugPrint('Failed to add transaction to Supabase: $e');
    }
  }

  // Request self-service deposit by Family (Pending status)
  Future<void> requestDeposit({
    required String familyId,
    required double amount,
    required String notes,
    String? receiptBase64,
    String? rt,
  }) async {
    final fam = _families.firstWhere((f) => f.id == familyId);
    final tx = TransactionModel(
      id: 'TX_${DateTime.now().millisecondsSinceEpoch}',
      familyId: familyId,
      familyName: fam.headName,
      type: 'Setoran',
      amount: amount,
      date: DateTime.now(),
      status: 'Pending',
      notes: notes,
      receiptImage: receiptBase64,
      rt: rt ?? fam.rt,
    );
    _transactions.insert(0, tx);
    await _saveToPrefs();
    notifyListeners();
    try {
      await Supabase.instance.client.from('transactions').insert({
        'id': tx.id,
        'family_id': tx.familyId,
        'family_name': tx.familyName,
        'type': tx.type,
        'amount': tx.amount,
        'date': tx.date.toIso8601String(),
        'status': tx.status,
        'notes': tx.notes,
        'receipt_image': tx.receiptImage,
        'rt': tx.rt,
      });
    } catch (e) {
      debugPrint('Failed to request deposit in Supabase: $e');
    }
  }

  // Admin approves pending transaction
  Future<void> approveTransaction(String transactionId) async {
    final idx = _transactions.indexWhere((t) => t.id == transactionId);
    if (idx != -1) {
      _transactions[idx] = _transactions[idx].copyWith(status: 'Approved');
      await _saveToPrefs();
      notifyListeners();
      try {
        await Supabase.instance.client
            .from('transactions')
            .update({'status': 'Approved'})
            .eq('id', transactionId);
      } catch (e) {
        debugPrint('Failed to approve transaction in Supabase: $e');
      }
    }
  }

  // Admin rejects pending transaction
  Future<void> rejectTransaction(
    String transactionId, {
    String reason = '',
  }) async {
    final idx = _transactions.indexWhere((t) => t.id == transactionId);
    if (idx != -1) {
      String notes = _transactions[idx].notes;
      if (reason.isNotEmpty) {
        notes += ' (Ditolak Admin: $reason)';
      } else {
        notes += ' (Ditolak Admin)';
      }
      _transactions[idx] = _transactions[idx].copyWith(
        status: 'Rejected',
        notes: notes,
      );
      await _saveToPrefs();
      notifyListeners();
      try {
        await Supabase.instance.client
            .from('transactions')
            .update({
              'status': 'Rejected',
              'notes': notes,
            })
            .eq('id', transactionId);
      } catch (e) {
        debugPrint('Failed to reject transaction in Supabase: $e');
      }
    }
  }

  // Set Cut-off Date
  Future<void> updateCutoffDate(DateTime date) async {
    _cutoffDate = date;
    await _saveToPrefs();
    notifyListeners();
  }

  // Add announcement
  Future<void> addAnnouncement(AnnouncementModel announcement) async {
    _announcements.insert(0, announcement);
    await _saveToPrefs();
    notifyListeners();
    try {
      await Supabase.instance.client.from('announcements').insert({
        'id': announcement.id,
        'title': announcement.title,
        'content': announcement.content,
        'is_important': announcement.isImportant,
        'date': announcement.date.toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to add announcement to Supabase: $e');
    }
  }

  // Delete announcement
  Future<void> deleteAnnouncement(String id) async {
    _announcements.removeWhere((a) => a.id == id);
    await _saveToPrefs();
    notifyListeners();
    try {
      await Supabase.instance.client.from('announcements').delete().eq('id', id);
    } catch (e) {
      debugPrint('Failed to delete announcement in Supabase: $e');
    }
  }

  // Reset demo databases
  Future<void> resetDemoData() async {
    _loadDummyData();
    await _saveToPrefs();
    notifyListeners();
  }

  // PERSISTENCE IMPLEMENTATION
  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final famJson = _families.map((f) => f.toMap()).toList();
      final txJson = _transactions.map((t) => t.toMap()).toList();
      final annJson = _announcements.map((a) => a.toMap()).toList();

      await prefs.setString('families_db', json.encode(famJson));
      await prefs.setString('transactions_db', json.encode(txJson));
      await prefs.setString('announcements_db', json.encode(annJson));
      await prefs.setString('cutoff_db', _cutoffDate.toIso8601String());
    } catch (e) {
      debugPrint('Failed to save to SharedPreferences: $e');
    }
  }

  Future<void> fetchAllFromSupabase() async {
    try {
      final client = Supabase.instance.client;

      // 1. Fetch Families
      final familiesRes = await client.from('families').select();
      final List<FamilyModel> loadedFamilies = (familiesRes as List).map((map) {
        return FamilyModel(
          id: map['id'] ?? '',
          headName: map['head_name'] ?? '',
          phone: map['phone'] ?? '',
          members: List<String>.from(map['members'] ?? []),
          savingsTarget: (map['savings_target'] ?? 0.0).toDouble(),
          targetType: map['target_type'] ?? 'Kambing',
          joinDate: DateTime.parse(map['join_date'] ?? DateTime.now().toIso8601String()),
          rt: map['rt'] ?? 'RT 01',
        );
      }).toList();

      // 2. Fetch Transactions (ordered by date desc)
      final transactionsRes = await client.from('transactions').select().order('date', ascending: false);
      final List<TransactionModel> loadedTransactions = (transactionsRes as List).map((map) {
        return TransactionModel(
          id: map['id'] ?? '',
          familyId: map['family_id'] ?? '',
          familyName: map['family_name'] ?? '',
          type: map['type'] ?? 'Setoran',
          amount: (map['amount'] ?? 0.0).toDouble(),
          date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
          status: map['status'] ?? 'Approved',
          notes: map['notes'] ?? '',
          receiptImage: map['receipt_image'],
          rt: map['rt'] ?? 'RT 01',
        );
      }).toList();

      // 3. Fetch Announcements (ordered by date desc)
      final announcementsRes = await client.from('announcements').select().order('date', ascending: false);
      final List<AnnouncementModel> loadedAnnouncements = (announcementsRes as List).map((map) {
        return AnnouncementModel(
          id: map['id'] ?? '',
          title: map['title'] ?? '',
          content: map['content'] ?? '',
          date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
          isImportant: map['is_important'] ?? false,
        );
      }).toList();

      _families = loadedFamilies;
      _transactions = loadedTransactions;
      _announcements = loadedAnnouncements;

      await _saveToPrefs();
      notifyListeners();
      debugPrint('✅ All data fetched from Supabase successfully');
    } catch (e) {
      debugPrint('❌ Failed to fetch data from Supabase: $e');
    }
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final famStr = prefs.getString('families_db');
      final txStr = prefs.getString('transactions_db');
      final annStr = prefs.getString('announcements_db');
      final cutoffStr = prefs.getString('cutoff_db');

      if (famStr == null || txStr == null) {
        // First boot, let's load gorgeous default mock data
        _loadDummyData();
        await _saveToPrefs();
      } else {
        final List<dynamic> famList = json.decode(famStr);
        final List<dynamic> txList = json.decode(txStr);
        final List<dynamic> annList = json.decode(annStr ?? '[]');

        _families = famList.map((x) => FamilyModel.fromMap(x)).toList();
        _transactions = txList.map((x) => TransactionModel.fromMap(x)).toList();
        _announcements = annList
            .map((x) => AnnouncementModel.fromMap(x))
            .toList();

        if (cutoffStr != null) {
          _cutoffDate = DateTime.parse(cutoffStr);
        } else {
          _cutoffDate = DateTime.now().add(const Duration(days: 60));
        }
      }
      notifyListeners();
      // Try to fetch latest data from Supabase asynchronously
      fetchAllFromSupabase();
    } catch (e) {
      debugPrint('Error loading from preferences, fallback to mock data: $e');
      _loadDummyData();
      notifyListeners();
      // Try to fetch latest data from Supabase asynchronously
      fetchAllFromSupabase();
    }
  }

  void _loadDummyData() {
    // 5 Gorgeous Families
    _families = [
      FamilyModel(
        id: 'FAM_1',
        headName: 'H. Slamet Rahardjo',
        phone: '08123456789',
        members: ['Hj. Aminah (Istri)', 'Ahmad (Anak)', 'Fatimah (Anak)'],
        savingsTarget: 24500000,
        targetType: 'Sapi Utuh',
        joinDate: DateTime.now().subtract(const Duration(days: 120)),
        rt: 'RT 01',
      ),
      FamilyModel(
        id: 'FAM_2',
        headName: 'Pak Budi Santoso',
        phone: '08234567890',
        members: ['Siti (Istri)', 'Roni (Anak)'],
        savingsTarget: 3500000,
        targetType: '1/7 Sapi',
        joinDate: DateTime.now().subtract(const Duration(days: 90)),
        rt: 'RT 02',
      ),
      FamilyModel(
        id: 'FAM_3',
        headName: 'Ustadz Ahmad Rifai',
        phone: '08345678901',
        members: ['Sarah (Istri)', 'Zainab (Anak)', 'Ali (Anak)'],
        savingsTarget: 3500000,
        targetType: 'Kambing',
        joinDate: DateTime.now().subtract(const Duration(days: 80)),
        rt: 'RT 03',
      ),
      FamilyModel(
        id: 'FAM_4',
        headName: 'Ibu Siti Aminah',
        phone: '08456789012',
        members: ['Hasan (Anak)', 'Husain (Anak)'],
        savingsTarget: 3500000,
        targetType: '1/7 Sapi',
        joinDate: DateTime.now().subtract(const Duration(days: 60)),
        rt: 'RT 04',
      ),
      FamilyModel(
        id: 'FAM_5',
        headName: 'Pak Yusuf Habibie',
        phone: '08567890123',
        members: ['Habibah (Istri)'],
        savingsTarget: 3500000,
        targetType: 'Kambing',
        joinDate: DateTime.now().subtract(const Duration(days: 30)),
        rt: 'RT 05',
      ),
    ];

    // Transaction History
    _transactions = [
      // FAM_1: H. Slamet Rahardjo - Target: Rp 24,500,000, Accumulated: Rp 18,000,000
      TransactionModel(
        id: 'TX_1',
        familyId: 'FAM_1',
        familyName: 'H. Slamet Rahardjo',
        type: 'Setoran',
        amount: 8000000,
        date: DateTime.now().subtract(const Duration(days: 100)),
        status: 'Approved',
        notes: 'Setoran Awal Qurban Sapi Utuh',
      ),
      TransactionModel(
        id: 'TX_2',
        familyId: 'FAM_1',
        familyName: 'H. Slamet Rahardjo',
        type: 'Setoran',
        amount: 5000000,
        date: DateTime.now().subtract(const Duration(days: 60)),
        status: 'Approved',
        notes: 'Tabungan Qurban Tahap 2',
      ),
      TransactionModel(
        id: 'TX_3',
        familyId: 'FAM_1',
        familyName: 'H. Slamet Rahardjo',
        type: 'Setoran',
        amount: 5000000,
        date: DateTime.now().subtract(const Duration(days: 30)),
        status: 'Approved',
        notes: 'Tabungan Qurban Tahap 3',
      ),

      // FAM_2: Pak Budi Santoso - Target: Rp 3,500,000, Accumulated: Rp 2,500,000
      TransactionModel(
        id: 'TX_4',
        familyId: 'FAM_2',
        familyName: 'Pak Budi Santoso',
        type: 'Setoran',
        amount: 1500000,
        date: DateTime.now().subtract(const Duration(days: 80)),
        status: 'Approved',
        notes: 'Setoran pertama 1/7 Sapi',
      ),
      TransactionModel(
        id: 'TX_5',
        familyId: 'FAM_2',
        familyName: 'Pak Budi Santoso',
        type: 'Setoran',
        amount: 1000000,
        date: DateTime.now().subtract(const Duration(days: 40)),
        status: 'Approved',
        notes: 'Tabungan bulanan Mei',
      ),

      // FAM_3: Ustadz Ahmad Rifai - Target: Rp 3,500,000, Accumulated: Rp 3,500,000 (Lunas!)
      TransactionModel(
        id: 'TX_6',
        familyId: 'FAM_3',
        familyName: 'Ustadz Ahmad Rifai',
        type: 'Setoran',
        amount: 2000000,
        date: DateTime.now().subtract(const Duration(days: 70)),
        status: 'Approved',
        notes: 'Setoran awal tabungan kambing',
      ),
      TransactionModel(
        id: 'TX_7',
        familyId: 'FAM_3',
        familyName: 'Ustadz Ahmad Rifai',
        type: 'Setoran',
        amount: 1500000,
        date: DateTime.now().subtract(const Duration(days: 15)),
        status: 'Approved',
        notes: 'Pelunasan Qurban Kambing',
      ),

      // FAM_4: Ibu Siti Aminah - Target: Rp 3,500,000, Accumulated: Rp 1,200,000
      TransactionModel(
        id: 'TX_8',
        familyId: 'FAM_4',
        familyName: 'Ibu Siti Aminah',
        type: 'Setoran',
        amount: 1200000,
        date: DateTime.now().subtract(const Duration(days: 50)),
        status: 'Approved',
        notes: 'Setoran 1/7 sapi Al-Falah',
      ),

      // FAM_5: Pak Yusuf Habibie - Target: Rp 3,500,000, Accumulated: Rp 500,000
      TransactionModel(
        id: 'TX_9',
        familyId: 'FAM_5',
        familyName: 'Pak Yusuf Habibie',
        type: 'Setoran',
        amount: 500000,
        date: DateTime.now().subtract(const Duration(days: 20)),
        status: 'Approved',
        notes: 'Tabungan Kambing Perdana',
      ),

      // SOME PENDING TRANSACTIONS (Self-service requested, admin needs to approve)
      TransactionModel(
        id: 'TX_PENDING_1',
        familyId: 'FAM_2',
        familyName: 'Pak Budi Santoso',
        type: 'Setoran',
        amount: 1000000,
        date: DateTime.now().subtract(const Duration(hours: 4)),
        status: 'Pending',
        notes: 'Transfer Bank Mandiri - Mohon Verifikasi',
      ),
      TransactionModel(
        id: 'TX_PENDING_2',
        familyId: 'FAM_4',
        familyName: 'Ibu Siti Aminah',
        type: 'Setoran',
        amount: 800000,
        date: DateTime.now().subtract(const Duration(days: 1)),
        status: 'Pending',
        notes: 'Titip Tunai Melalui Relawan Masjid',
      ),
      TransactionModel(
        id: 'TX_WITHDRAW_1',
        familyId: 'FAM_5',
        familyName: 'Pak Yusuf Habibie',
        type: 'Penarikan',
        amount: 100000,
        date: DateTime.now().subtract(const Duration(days: 5)),
        status: 'Approved',
        notes: 'Koreksi penarikan administratif',
      ),
    ];

    // Announcements
    _announcements = [
      AnnouncementModel(
        id: 'ANN_1',
        title: 'Batas Akhir (Cut-off) Tabungan Qurban',
        content:
            'Diberitahukan kepada seluruh jamaah bahwa batas akhir penyetoran tabungan qurban periode 1447 H adalah 10 hari sebelum Idul Adha. Harap melakukan pelunasan sebelum tanggal tersebut agar pembelian hewan qurban dapat dikoordinasikan secara optimal oleh panitia.',
        date: DateTime.now().subtract(const Duration(days: 2)),
        isImportant: true,
      ),
      AnnouncementModel(
        id: 'ANN_2',
        title: 'Update Harga Standar Hewan Qurban 1447 H',
        content:
            'Berdasarkan rapat panitia qurban masjid Al-Falah, harga standar hewan qurban tahun ini adalah:\n- 1 Ekor Kambing: Rp 3.500.000\n- 1/7 Sapi (Iuran Kelompok): Rp 3.500.000\n- 1 Ekor Sapi Utuh: Rp 24.500.000\n\nBagi jamaah yang tabungannya telah mencapai target, panitia akan segera mengonfirmasi status keikutsertaan.',
        date: DateTime.now().subtract(const Duration(days: 5)),
        isImportant: false,
      ),
      AnnouncementModel(
        id: 'ANN_3',
        title: 'Layanan Jemput Setoran Qurban Manual',
        content:
            'Bagi sesepuh atau jamaah yang mengalami kendala melakukan penyetoran ke masjid atau transfer, panitia masjid menyediakan layanan jemput setoran ke rumah. Hubungi Admin Masjid Al-Falah via WA untuk menjadwalkan petugas relawan.',
        date: DateTime.now().subtract(const Duration(days: 10)),
        isImportant: false,
      ),
    ];

    _cutoffDate = DateTime.now().add(const Duration(days: 60));
  }
}

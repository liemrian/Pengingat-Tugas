import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _tugasCtrl = TextEditingController(); 
  final _deadlineCtrl = TextEditingController();
  
  String _selectedPriority = 'Medium'; 
  final List<String> _priorities = ['Urgent', 'Medium', 'Low'];

  List<String> _courseList = [];
  String? _selectedCourse;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final db = await DbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('courses', orderBy: 'id ASC');
    setState(() {
      _courseList = maps.map((m) => m['nama_matkul'] as String).toList();
      if (_courseList.isNotEmpty) {
        _selectedCourse = _courseList.first;
      }
    });
  }

  // Fungsi sakti buat ngubah tanggal robot jadi format Hari, Tanggal Bulan Tahun Indonesia
  String _formatKeIndonesia(DateTime date) {
    final listHari = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    final listBulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    
    String namaHari = listHari[date.weekday == 7 ? 0 : date.weekday];
    String tanggal = date.day.toString().padLeft(2, '0');
    String namaBulan = listBulan[date.month - 1];
    String tahun = date.year.toString();
    
    return "$namaHari, $tanggal $namaBulan $tahun";
  }

  Future<void> _pilihTanggal() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _deadlineCtrl.text = _formatKeIndonesia(pickedDate); // Set pake format Indonesia bre!
      });
    }
  }

  Future<void> _simpanTugas() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCourse == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Atur mata kuliah di pengaturan dulu, bre!')));
      return;
    }

    try {
      final db = await DbHelper.database;
      await db.insert('tasks', {
        'tugas': _tugasCtrl.text,
        'matkul': _selectedCourse,
        'deadline': _deadlineCtrl.text,
        'status': 'Pending',
        'prioritas': _selectedPriority 
      });

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Tambah Tugas Baru', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      ),
      body: _courseList.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _tugasCtrl, 
                      decoration: InputDecoration(labelText: 'Nama Tugas', hintText: 'Misal: Bikin Parser Aritmatika', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.white), 
                      validator: (v) => v!.isEmpty ? 'Nama tugas wajib diisi!' : null
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedCourse,
                      decoration: InputDecoration(labelText: 'Mata Kuliah', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.white),
                      items: _courseList.map((String c) => DropdownMenuItem<String>(value: c, child: Text(c))).toList(),
                      onChanged: (val) => setState(() => _selectedCourse = val),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _deadlineCtrl,
                      readOnly: true, 
                      decoration: InputDecoration(labelText: 'Pilih Batas Waktu (Deadline)', suffixIcon: const Icon(Icons.calendar_today_rounded, color: Color(0xFF4F46E5)), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.white),
                      onTap: _pilihTanggal, 
                      validator: (v) => v!.isEmpty ? 'Wajib pilih tanggal deadline!' : null,
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedPriority,
                      decoration: InputDecoration(labelText: 'Tingkat Prioritas', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.white),
                      items: _priorities.map((String p) => DropdownMenuItem<String>(value: p, child: Text(p))).toList(),
                      onChanged: (val) => setState(() => _selectedPriority = val!),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity, 
                      height: 54, 
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4F46E5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 2), 
                        onPressed: _simpanTugas, 
                        child: const Text('Simpan Tugas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))
                      )
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
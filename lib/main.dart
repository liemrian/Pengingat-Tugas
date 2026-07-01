import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'screens/login.dart'; 
import 'screens/add_task.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DbHelper.database; 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pengingat Tugas',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF4F46E5),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const LoginPage(), 
    );
  }
}

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  List<Map<String, dynamic>> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final db = await DbHelper.database;
    final data = await db.query('tasks', orderBy: 'id DESC');
    setState(() {
      _tasks = data;
    });
  }

  Future<void> _toggleStatus(int id, String statusSaatIni) async {
    final db = await DbHelper.database;
    String statusBaru = (statusSaatIni == 'Selesai') ? 'Pending' : 'Selesai';
    await db.update('tasks', {'status': statusBaru}, where: 'id = ?', whereArgs: [id]);
    _loadTasks();
  }

  Future<void> _hapusTugas(int id) async {
    final db = await DbHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    _loadTasks();
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Urgent': return const Color(0xFFEF4444);
      case 'Medium': return const Color(0xFFF59E0B);
      case 'Low': return const Color(0xFF10B981);
      default: return Colors.grey;
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi'),
        content: const Text('Yakin mau keluar dari aplikasi, bre?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage()));
            },
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int total = _tasks.length;
    int selesai = _tasks.where((t) => t['status'] == 'Selesai').length;
    int pending = total - selesai;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengingat Tugas', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Color(0xFF64748B)),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => const CourseSettingsPage()));
              _loadTasks(); 
            },
          ),
          IconButton(icon: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444)), onPressed: _confirmLogout),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                _buildStatCard("Total", total.toString(), const Color(0xFF4F46E5), Icons.assignment_rounded),
                const SizedBox(width: 8),
                _buildStatCard("Selesai", selesai.toString(), const Color(0xFF10B981), Icons.check_circle_rounded),
                const SizedBox(width: 8),
                _buildStatCard("Pending", pending.toString(), const Color(0xFFF59E0B), Icons.pending_actions_rounded),
              ],
            ),
          ),
          Expanded(
            child: _tasks.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final item = _tasks[index];
                      bool isSelesai = item['status'] == 'Selesai';
                      String prio = item['prioritas'] ?? 'Medium';
                      Color colorPrio = _getPriorityColor(prio);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                Container(width: 6, color: colorPrio),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item['tugas'] ?? '', 
                                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, decoration: isSelesai ? TextDecoration.lineThrough : null, color: isSelesai ? Colors.grey[400] : const Color(0xFF1E293B))
                                              ),
                                            ),
                                            Container(
                                              margin: const EdgeInsets.only(right: 8),
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(color: colorPrio.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                              child: Text(prio, style: TextStyle(color: colorPrio, fontSize: 10, fontWeight: FontWeight.bold)),
                                            )
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text("Matkul: ${item['matkul']}", style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(Icons.calendar_month_rounded, size: 14, color: isSelesai ? Colors.grey[400] : const Color(0xFF64748B)),
                                            const SizedBox(width: 4),
                                            Text(
                                              item['deadline'] ?? '', 
                                              style: TextStyle(fontSize: 12, color: isSelesai ? Colors.grey[400] : const Color(0xFF64748B), fontWeight: FontWeight.bold)
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(isSelesai ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: isSelesai ? const Color(0xFF10B981) : Colors.grey[400], size: 24), 
                                      onPressed: () => _toggleStatus(item['id'], item['status'])
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 22), 
                                      onPressed: () => _hapusTugas(item['id'])
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4F46E5),
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddTaskPage()));
          _loadTasks();
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatCard(String title, String count, Color col, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100, width: 1), // DI SINI UDAH FIX PAKE BORDER.ALL BLAY!
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: col, size: 20),
            const SizedBox(height: 8),
            Text(count, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            Text(title, style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_turned_in_outlined, size: 72, color: Colors.grey[300]),
          const SizedBox(height: 14),
          const Text('Belum ada tugas lokal nih, santai dulu bre!', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class CourseSettingsPage extends StatefulWidget {
  const CourseSettingsPage({super.key});

  @override
  State<CourseSettingsPage> createState() => _CourseSettingsPageState();
}

class _CourseSettingsPageState extends State<CourseSettingsPage> {
  List<Map<String, dynamic>> _courses = [];
  final _courseCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final db = await DbHelper.database;
    final data = await db.query('courses', orderBy: 'id DESC');
    setState(() {
      _courses = data;
    });
  }

  Future<void> _tambahMatkul() async {
    if (_courseCtrl.text.isEmpty) return;
    final db = await DbHelper.database;
    await db.insert('courses', {'nama_matkul': _courseCtrl.text});
    _courseCtrl.clear();
    _loadCourses();
  }

  Future<void> _hapusMatkul(int id) async {
    final db = await DbHelper.database;
    await db.delete('courses', where: 'id = ?', whereArgs: [id]);
    _loadCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Kelola Mata Kuliah', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(controller: _courseCtrl, decoration: InputDecoration(hintText: 'Tambah matkul baru...', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4F46E5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: _tambahMatkul,
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _courses.isEmpty
                  ? const Center(child: Text('Belum ada mata kuliah lokal, bre.'))
                  : ListView.builder(
                      itemCount: _courses.length,
                      itemBuilder: (context, index) {
                        final item = _courses[index];
                        return Card(
                          color: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade100)),
                          child: ListTile(
                            title: Text(item['nama_matkul'], style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                            trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)), onPressed: () => _hapusMatkul(item['id'])),
                          ),
                        );
                      },
                    ),
            )
          ],
        ),
      ),
    );
  }
}
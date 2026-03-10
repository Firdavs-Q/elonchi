import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onJobChanged;
  const ProfileScreen({super.key, this.onJobChanged});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<dynamic> myJobs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMyJobs();
  }

  Future<void> fetchMyJobs() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/jobs'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> allJobs = [];
        if (data is List) {
          allJobs = data;
        } else if (data is Map && data['data'] != null) {
          allJobs = data['data'];
        } else if (data is Map) {
          allJobs = [data];
        }
        setState(() {
          myJobs = allJobs;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Xato: $e'),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> deleteJob(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.delete_rounded,
                    color: Color(0xFFDC2626), size: 28),
              ),
              const SizedBox(height: 16),
              const Text(
                'Elonni o\'chirish',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bu elonni o\'chirmoqchimisiz?\nBu amalni bekor qilib bo\'lmaydi.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      child: const Text('Bekor',
                          style: TextStyle(color: Color(0xFF64748B))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('O\'chirish'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm == true) {
      try {
        // URL dagi bo'sh joy olib tashlandi (muhim!)
        final response = await http.delete(
          Uri.parse('http://127.0.0.1:8000/api/jobs/$id'),
        );

        if (response.statusCode == 200 || response.statusCode == 204) {
          await fetchMyJobs();
          widget.onJobChanged?.call();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Elon muvaffaqiyatli o\'chirildi'),
                backgroundColor: const Color(0xFF059669),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('O\'chirishda xato: ${response.statusCode}'),
                backgroundColor: const Color(0xFFDC2626),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Xato: $e'),
              backgroundColor: const Color(0xFFDC2626),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    }
  }

  void editJob(dynamic job) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditJobScreen(job: job),
      ),
    );
    // Natijadan qat'iy nazar sahifani yangilaymiz
    if (mounted) {
      await fetchMyJobs();
      widget.onJobChanged?.call();
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'faol':
        return const Color(0xFF059669);
      case 'vaqtincha':
        return const Color(0xFFD97706);
      case 'yopiq':
        return const Color(0xFFDC2626);
      default:
        return Colors.grey;
    }
  }

  String getCurrencySymbol(String valyuta) {
    switch (valyuta.toLowerCase()) {
      case 'usd': return '\$';
      case 'eur': return '€';
      case 'rub': return '₽';
      case 'uzs': return "so'm";
      default: return valyuta.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mening Elonlarim',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        '${myJobs.length} ta elon',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.refresh_rounded,
                          color: Color(0xFF2563EB), size: 20),
                      onPressed: fetchMyJobs,
                      padding: const EdgeInsets.all(8),
                      constraints: const BoxConstraints(),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xFF2563EB)))
                  : myJobs.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: const Icon(Icons.post_add_rounded,
                                    size: 48, color: Color(0xFFCBD5E1)),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Hali elon bermagansiz',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                          itemCount: myJobs.length,
                          itemBuilder: (context, index) {
                            final job = myJobs[index];
                            final statusColor = getStatusColor(job['status'] ?? '');

                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF2563EB)
                                                .withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '#${job['id']}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF2563EB),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                                color: statusColor.withOpacity(0.3)),
                                          ),
                                          child: Text(
                                            job['status'].toString().toUpperCase(),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: statusColor,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    Text(
                                      job['ish_turi'].toString(),
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E293B),
                                        letterSpacing: -0.3,
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF059669)
                                                .withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '${job['oylik_min']} - ${job['oylik_max']} ${getCurrencySymbol(job['valyuta'] ?? '')}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF059669),
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 8),

                                    Row(
                                      children: [
                                        const Icon(Icons.location_on_rounded,
                                            color: Color(0xFF94A3B8), size: 15),
                                        const SizedBox(width: 4),
                                        Text(job['manzil'] ?? '',
                                            style: const TextStyle(
                                                color: Color(0xFF64748B),
                                                fontSize: 13)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.phone_rounded,
                                            color: Color(0xFF2563EB), size: 15),
                                        const SizedBox(width: 4),
                                        Text(job['telefon'] ?? '',
                                            style: const TextStyle(
                                              color: Color(0xFF2563EB),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            )),
                                      ],
                                    ),

                                    const SizedBox(height: 14),
                                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                                    const SizedBox(height: 14),

                                    Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => editJob(job),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  vertical: 10),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF2563EB)
                                                    .withOpacity(0.08),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.edit_rounded,
                                                      color: Color(0xFF2563EB),
                                                      size: 16),
                                                  SizedBox(width: 6),
                                                  Text(
                                                    'Tahrirlash',
                                                    style: TextStyle(
                                                      color: Color(0xFF2563EB),
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => deleteJob(job['id']),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  vertical: 10),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFDC2626)
                                                    .withOpacity(0.08),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.delete_rounded,
                                                      color: Color(0xFFDC2626),
                                                      size: 16),
                                                  SizedBox(width: 6),
                                                  Text(
                                                    'O\'chirish',
                                                    style: TextStyle(
                                                      color: Color(0xFFDC2626),
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== EDIT JOB SCREEN =====
class EditJobScreen extends StatefulWidget {
  final dynamic job;

  const EditJobScreen({super.key, required this.job});

  @override
  State<EditJobScreen> createState() => _EditJobScreenState();
}

class _EditJobScreenState extends State<EditJobScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ishTuriController;
  late TextEditingController _oylikMinController;
  late TextEditingController _oylikMaxController;
  late TextEditingController _manzilController;
  late TextEditingController _telefonController;
  late TextEditingController _descriptionController;
  late String _valyuta;
  late String _status;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _ishTuriController =
        TextEditingController(text: widget.job['ish_turi']?.toString() ?? '');
    _oylikMinController =
        TextEditingController(text: widget.job['oylik_min']?.toString() ?? '0');
    _oylikMaxController =
        TextEditingController(text: widget.job['oylik_max']?.toString() ?? '0');
    _manzilController =
        TextEditingController(text: widget.job['manzil']?.toString() ?? '');
    _telefonController =
        TextEditingController(text: widget.job['telefon']?.toString() ?? '');
    _descriptionController =
        TextEditingController(text: widget.job['description']?.toString() ?? '');

    // Valyuta va statusni tekshirib olish
    final valyutaList = ['usd', 'uzs', 'eur', 'rub'];
    final rawValyuta = widget.job['valyuta']?.toString().toLowerCase() ?? 'usd';
    _valyuta = valyutaList.contains(rawValyuta) ? rawValyuta : 'usd';

    final statusList = ['faol', 'vaqtincha', 'yopiq'];
    final rawStatus = widget.job['status']?.toString().toLowerCase() ?? 'faol';
    _status = statusList.contains(rawStatus) ? rawStatus : 'faol';
  }

  Future<void> updateJob() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final jobData = {
      'ish_turi': _ishTuriController.text.trim(),
      'oylik_min': int.tryParse(_oylikMinController.text) ?? 0,
      'oylik_max': int.tryParse(_oylikMaxController.text) ?? 0,
      'valyuta': _valyuta,
      'manzil': _manzilController.text.trim(),
      'telefon': _telefonController.text.trim(),
      'description': _descriptionController.text.trim(),
      'status': _status,
    };

    try {
      // URL dagi bo'sh joy olib tashlandi (muhim!)
      final response = await http.put(
        Uri.parse('http://127.0.0.1:8000/api/jobs/${widget.job['id']}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(jobData),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Elon muvaffaqiyatli yangilandi'),
              backgroundColor: const Color(0xFF059669),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      } else {
        throw Exception('Server xatosi: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Xato: $e'),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 20),
      labelStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: const Text(
          'Elonni Tahrirlash',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Color(0xFF1E293B),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFF1F5F9)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _ishTuriController,
                decoration: _inputDecoration('Ish turi', Icons.work_rounded),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Ish turini kiriting' : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _oylikMinController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('Min oylik', Icons.money_off_rounded),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Kiriting' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _oylikMaxController,
                      keyboardType: TextInputType.number,
                      decoration:
                          _inputDecoration('Max oylik', Icons.attach_money_rounded),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Kiriting' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _valyuta,
                decoration:
                    _inputDecoration('Valyuta', Icons.currency_exchange_rounded),
                items: ['usd', 'uzs', 'eur', 'rub'].map((v) {
                  return DropdownMenuItem(
                      value: v, child: Text(v.toUpperCase()));
                }).toList(),
                onChanged: (v) => setState(() => _valyuta = v!),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _manzilController,
                decoration: _inputDecoration('Manzil', Icons.location_on_rounded),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Manzilni kiriting' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _telefonController,
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration('Telefon', Icons.phone_rounded),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Telefonni kiriting' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: _inputDecoration('Status', Icons.info_rounded),
                items: ['faol', 'vaqtincha', 'yopiq'].map((v) {
                  return DropdownMenuItem(
                      value: v, child: Text(v.toUpperCase()));
                }).toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Tavsif',
                  alignLabelWithHint: true,
                  labelStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: Color(0xFF2563EB), width: 1.5),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFF),
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _isLoading ? null : updateJob,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'SAQLASH',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ishTuriController.dispose();
    _oylikMinController.dispose();
    _oylikMaxController.dispose();
    _manzilController.dispose();
    _telefonController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
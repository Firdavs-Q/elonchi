import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../main.dart';

class AllJobsScreen extends StatefulWidget {
  final VoidCallback? onSaveToggle;
  const AllJobsScreen({super.key, this.onSaveToggle});

  @override
  State<AllJobsScreen> createState() => _AllJobsScreenState();
}

class _AllJobsScreenState extends State<AllJobsScreen> {
  List<dynamic> jobs = [];
  List<dynamic> filteredJobs = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchJobs();
  }

  Future<void> fetchJobs() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/jobs'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          if (data is List) {
            jobs = data;
          } else if (data is Map && data['data'] != null) {
            jobs = data['data'];
          } else if (data is Map) {
            jobs = [data];
          }
          filteredJobs = jobs;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Server xatosi: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Xatolik: $e';
        isLoading = false;
      });
    }
  }

  void filterJobs(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredJobs = jobs;
      } else {
        filteredJobs = jobs.where((job) {
          return job['ish_turi'].toString().toLowerCase().contains(query.toLowerCase()) ||
              job['manzil'].toString().toLowerCase().contains(query.toLowerCase()) ||
              job['description'].toString().toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  void toggleSave(dynamic job) {
    setState(() {
      SavedJobsState.toggle(Map<String, dynamic>.from(job));
    });
    widget.onSaveToggle?.call();
    final isSaved = SavedJobsState.isSaved(job['id']);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isSaved ? 'Saqlanganlarga qo\'shildi' : 'Saqlanganlardan o\'chirildi'),
        backgroundColor: isSaved ? const Color(0xFF2563EB) : Colors.grey.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'faol':
      case 'aktiv':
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
      case 'usd':
        return '\$';
      case 'eur':
        return '€';
      case 'rub':
        return '₽';
      case 'uzs':
        return "so'm";
      default:
        return valyuta.toUpperCase();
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Barcha Elonlar',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                          letterSpacing: -0.5,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2563EB), size: 20),
                          onPressed: fetchJobs,
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      onChanged: filterJobs,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
                      decoration: InputDecoration(
                        hintText: 'Ish yoki manzil bo\'yicha qidirish...',
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Count
            if (!isLoading && errorMessage.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Row(
                  children: [
                    Text(
                      '${filteredJobs.length} ta elon topildi',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

            // List
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xFF2563EB)),
                    )
                  : errorMessage.isNotEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.wifi_off_rounded, size: 56, color: Colors.grey.shade300),
                              const SizedBox(height: 16),
                              Text(errorMessage,
                                  style: const TextStyle(color: Color(0xFF94A3B8))),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: fetchJobs,
                                icon: const Icon(Icons.refresh_rounded, size: 18),
                                label: const Text('Qayta urinish'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2563EB),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ],
                          ),
                        )
                      : filteredJobs.isEmpty
                          ? const Center(child: Text('Elon topilmadi'))
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                              itemCount: filteredJobs.length,
                              itemBuilder: (context, index) {
                                final job = filteredJobs[index];
                                final isSaved = SavedJobsState.isSaved(job['id']);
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
                                        // Top row
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF2563EB).withOpacity(0.08),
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
                                            Row(
                                              children: [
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
                                                const SizedBox(width: 4),
                                                GestureDetector(
                                                  onTap: () => toggleSave(job),
                                                  child: Container(
                                                    padding: const EdgeInsets.all(6),
                                                    decoration: BoxDecoration(
                                                      color: isSaved
                                                          ? const Color(0xFFDC2626).withOpacity(0.08)
                                                          : const Color(0xFFF1F5F9),
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                    child: Icon(
                                                      isSaved
                                                          ? Icons.favorite_rounded
                                                          : Icons.favorite_border_rounded,
                                                      color: isSaved
                                                          ? const Color(0xFFDC2626)
                                                          : const Color(0xFF94A3B8),
                                                      size: 20,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 14),

                                        // Job title
                                        Text(
                                          job['ish_turi'].toString(),
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1E293B),
                                            letterSpacing: -0.3,
                                          ),
                                        ),

                                        const SizedBox(height: 10),

                                        // Salary
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 10, vertical: 5),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF059669).withOpacity(0.08),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(Icons.attach_money_rounded,
                                                      color: Color(0xFF059669), size: 16),
                                                  Text(
                                                    '${job['oylik_min']} - ${job['oylik_max']} ${getCurrencySymbol(job['valyuta'] ?? '')}',
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      color: Color(0xFF059669),
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 10),

                                        // Location & Phone
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on_rounded,
                                                color: Color(0xFF94A3B8), size: 16),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                job['manzil'] ?? '',
                                                style: const TextStyle(
                                                    color: Color(0xFF64748B), fontSize: 13),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(Icons.phone_rounded,
                                                color: Color(0xFF2563EB), size: 16),
                                            const SizedBox(width: 4),
                                            Text(
                                              job['telefon'] ?? '',
                                              style: const TextStyle(
                                                color: Color(0xFF2563EB),
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),

                                        if (job['description'] != null &&
                                            job['description'].toString().isNotEmpty) ...[
                                          const SizedBox(height: 12),
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF8FAFF),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              job['description'],
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF64748B),
                                                height: 1.5,
                                              ),
                                            ),
                                          ),
                                        ],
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
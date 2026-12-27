import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/local_store.dart';
import '../../../models/quotation.dart';

class QuotationsScreen extends StatefulWidget {
  const QuotationsScreen({super.key});

  @override
  State<QuotationsScreen> createState() => _QuotationsScreenState();
}

class _QuotationsScreenState extends State<QuotationsScreen> {
  List<Quotation> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final email = await AuthService.currentUser();
    final data = await LocalStore.loadQuotationsFor(email);
    if (!mounted) return;
    setState(() {
      items = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes devis')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const EmptyState(
                  icon: Icons.request_quote_outlined,
                  title: 'Aucun devis',
                  message:
                      'Les devis INTERCOCINA apparaîtront ici après étude de votre demande.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final q = items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(q.projectName,
                                      style: AppTypography.subtitle),
                                ),
                                StatusChip(
                                  label: q.status,
                                  color: statusColor(q.status),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('${q.id} · ${q.date}',
                                style: AppTypography.caption),
                            if (q.summary != null) ...[
                              const SizedBox(height: 10),
                              Text(q.summary!, style: AppTypography.body),
                            ],
                            const SizedBox(height: 10),
                            Text(
                              q.amountLabel ?? 'Sur devis INTERCOCINA',
                              style: AppTypography.subtitle.copyWith(
                                color: AppColors.taupe,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

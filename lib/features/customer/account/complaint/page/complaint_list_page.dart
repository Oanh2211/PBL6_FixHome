import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:flutter/material.dart';
import '../api/complaint_api.dart';
import '../model/complaint_model.dart';
import 'complaint_detail_page.dart';

class ComplaintListPage extends StatefulWidget {
  const ComplaintListPage({super.key});

  @override
  State<ComplaintListPage> createState() => _ComplaintListPageState();
}

class _ComplaintListPageState extends State<ComplaintListPage> {
  final _api = ComplaintApi();
  late Future<List<ComplaintModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getComplaints();
  }

  Future<void> _refresh() async {
    setState(() => _future = _api.getComplaints());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'customer.complaint.list_title'.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<List<ComplaintModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'customer.complaint.load_error'.tr(),
                style: const TextStyle(color: AppColors.error),
              ),
            );
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.65,
                    child: Center(
                      child: Text(
                        'customer.complaint.empty'.tr(),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final complaint = items[index];
                return InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ComplaintDetailPage(complaintId: complaint.id),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'customer.complaint.types.${complaint.complaintType}'
                              .tr(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          complaint.content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_outlined,
                              size: 15,
                              color: AppColors.textHint,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                complaint.createdAt == null
                                    ? 'customer.complaint.time_not_available'
                                          .tr()
                                    : DateFormat(
                                        'dd/MM/yyyy HH:mm',
                                      ).format(complaint.createdAt!.toLocal()),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: complaint.resolvedAt == null
                                    ? const Color(0xFFFFF7ED)
                                    : AppColors.success.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    complaint.resolvedAt == null
                                        ? Icons.schedule_rounded
                                        : Icons.check_circle_rounded,
                                    size: 13,
                                    color: complaint.resolvedAt == null
                                        ? const Color(0xFFEA580C)
                                        : const Color(0xFF15803D),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    complaint.resolvedAt == null
                                        ? 'customer.complaint.pending'.tr()
                                        : 'customer.complaint.resolved'.tr(),
                                    style: TextStyle(
                                      color: complaint.resolvedAt == null
                                          ? const Color(0xFFEA580C)
                                          : const Color(0xFF15803D),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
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
          );
        },
      ),
    );
  }
}

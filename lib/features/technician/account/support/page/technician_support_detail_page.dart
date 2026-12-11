import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:flutter/material.dart';

import '../api/technician_support_api.dart';
import '../model/technician_support_ticket_model.dart';

class TechnicianSupportDetailPage extends StatefulWidget {
  final int ticketId;

  const TechnicianSupportDetailPage({super.key, required this.ticketId});

  @override
  State<TechnicianSupportDetailPage> createState() =>
      _TechnicianSupportDetailPageState();
}

class _TechnicianSupportDetailPageState
    extends State<TechnicianSupportDetailPage> {
  final TechnicianSupportApi _api = TechnicianSupportApi();
  late Future<TechnicianSupportTicketModel> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getTicketDetail(widget.ticketId);
  }

  Future<void> _refresh() async {
    final future = _api.getTicketDetail(widget.ticketId);
    setState(() => _future = future);
    await future;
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
          'technician.account.support_ticket.detail_title'.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<TechnicianSupportTicketModel>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'technician.account.support_ticket.load_error'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        'technician.account.support_ticket.retry'.tr(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final ticket = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _InfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              ticket.ticketCode.isNotEmpty
                                  ? ticket.ticketCode
                                  : '#${ticket.id}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _StatusBadge(status: ticket.status),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _LabelValue(
                        label: 'technician.account.support_ticket.category'
                            .tr(),
                        value:
                            'technician.account.support_ticket.categories.${ticket.category}'
                                .tr(),
                      ),
                      if (ticket.requestType.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _LabelValue(
                          label:
                              'technician.account.support_ticket.request_type'
                                  .tr(),
                          value:
                              'technician.account.support_ticket.request_types.${ticket.requestType}'
                                  .tr(),
                        ),
                      ],
                      if (ticket.orderCode.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _LabelValue(
                          label: 'technician.account.support_ticket.order'.tr(),
                          value: ticket.orderCode,
                        ),
                      ],
                      const Divider(height: 24),
                      Text(
                        ticket.subject,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ticket.content,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      if (ticket.createdAt != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          '${'technician.account.support_ticket.created_at'.tr()}: '
                          '${DateFormat('dd/MM/yyyy HH:mm').format(ticket.createdAt!.toLocal())}',
                          style: const TextStyle(
                            color: AppColors.textHint,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _InfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'technician.account.support_ticket.resolution'.tr(),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ticket.resolution.isNotEmpty
                            ? ticket.resolution
                            : 'technician.account.support_ticket.no_resolution'
                                  .tr(),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (ticket.media.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _InfoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'technician.account.support_ticket.evidence'.tr(),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final media in ticket.media)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  media.fileUrl,
                                  width: 96,
                                  height: 96,
                                  fit: BoxFit.cover,
                                  semanticLabel:
                                      'technician.account.support_ticket.evidence'
                                          .tr(),
                                  errorBuilder: (_, _, _) => Container(
                                    width: 96,
                                    height: 96,
                                    color: AppColors.surfaceMuted,
                                    child: const Icon(
                                      Icons.broken_image_outlined,
                                      color: AppColors.textHint,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                if (ticket.history.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _InfoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'technician.account.support_ticket.history'.tr(),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final item in ticket.history)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.history,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.publicNote.isNotEmpty
                                            ? item.publicNote
                                            : item.status.replaceAll('_', ' '),
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 13,
                                        ),
                                      ),
                                      if (item.actorRole.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          item.actorRole.replaceAll('_', ' '),
                                          style: const TextStyle(
                                            color: AppColors.textHint,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                      if (item.createdAt != null) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          DateFormat(
                                            'dd/MM/yyyy HH:mm',
                                          ).format(item.createdAt!.toLocal()),
                                          style: const TextStyle(
                                            color: AppColors.textHint,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;

  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _LabelValue extends StatelessWidget {
  final String label;
  final String value;

  const _LabelValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 104,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textHint, fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.isEmpty ? '—' : status.replaceAll('_', ' ').toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

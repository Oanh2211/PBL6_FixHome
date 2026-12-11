import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:flutter/material.dart';

import '../api/technician_support_api.dart';
import '../model/technician_support_ticket_model.dart';
import 'technician_support_create_page.dart';
import 'technician_support_detail_page.dart';

class TechnicianSupportListPage extends StatefulWidget {
  const TechnicianSupportListPage({super.key});

  @override
  State<TechnicianSupportListPage> createState() =>
      _TechnicianSupportListPageState();
}

class _TechnicianSupportListPageState extends State<TechnicianSupportListPage> {
  final TechnicianSupportApi _api = TechnicianSupportApi();
  late Future<List<TechnicianSupportTicketModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getTickets();
  }

  Future<void> _refresh() async {
    final future = _api.getTickets();
    setState(() => _future = future);
    await future;
  }

  Future<void> _createTicket() async {
    final ticket = await Navigator.push<TechnicianSupportTicketModel>(
      context,
      MaterialPageRoute(builder: (_) => const TechnicianSupportCreatePage()),
    );
    if (!mounted || ticket == null) return;
    setState(() => _future = _api.getTickets());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('technician.account.support_ticket.create_success'.tr()),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _openDetail(int ticketId) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => TechnicianSupportDetailPage(ticketId: ticketId),
      ),
    );
    if (mounted) setState(() => _future = _api.getTickets());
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
          'technician.account.support_ticket.title'.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createTicket,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('technician.account.support_ticket.new_request'.tr()),
      ),
      body: FutureBuilder<List<TechnicianSupportTicketModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError) {
            return _ErrorState(
              onRetry: _refresh,
              message: 'technician.account.support_ticket.load_error'.tr(),
            );
          }

          final tickets = snapshot.data ?? const [];
          if (tickets.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.6,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.support_agent_outlined,
                            size: 48,
                            color: AppColors.textHint,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'technician.account.support_ticket.empty'.tr(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: tickets.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final ticket = tickets[index];
                return Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => _openDetail(ticket.id),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  ticket.subject,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _TicketStatus(status: ticket.status),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            ticket.ticketCode.isNotEmpty
                                ? ticket.ticketCode
                                : '#${ticket.id}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (ticket.orderCode.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              '${'technician.account.support_ticket.order'.tr()}: ${ticket.orderCode}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          if (ticket.content.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              ticket.content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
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
                                  ticket.createdAt == null
                                      ? 'technician.account.support_ticket.time_not_available'
                                            .tr()
                                      : DateFormat(
                                          'dd/MM/yyyy HH:mm',
                                        ).format(ticket.createdAt!.toLocal()),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: AppColors.textHint,
                              ),
                            ],
                          ),
                        ],
                      ),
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

class _TicketStatus extends StatelessWidget {
  final String status;

  const _TicketStatus({required this.status});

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

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text('technician.account.support_ticket.retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/customer/activity/api/activity_api_service.dart';
import 'package:fixhome/features/customer/activity/model/repair_report_model.dart';
import 'package:fixhome/features/shared/widget/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class RepairReportPage extends StatefulWidget {
  final int orderId;

  const RepairReportPage({super.key, required this.orderId});

  @override
  State<RepairReportPage> createState() => _RepairReportPageState();
}

class _RepairReportPageState extends State<RepairReportPage> {
  final ActivityApiService _apiService = ActivityApiService();
  late Future<RepairReportModel> _reportFuture;

  @override
  void initState() {
    super.initState();
    _reportFuture = _apiService.getRepairReport(widget.orderId);
  }

  void _retry() {
    setState(() {
      _reportFuture = _apiService.getRepairReport(widget.orderId);
    });
  }

  String _formatCurrency(BuildContext context, num amount) {
    final locale = context.locale.toString();
    final formattedAmount = NumberFormat.decimalPattern(locale).format(amount);
    final currencySuffix = context.locale.languageCode == 'vi' ? 'đ' : 'VND';
    return '$formattedAmount $currencySuffix';
  }

  String _formatPriceRange(BuildContext context, num minAmount, num maxAmount) {
    if (minAmount == maxAmount) {
      return _formatCurrency(context, minAmount);
    }
    return '${_formatCurrency(context, minAmount)} - ${_formatCurrency(context, maxAmount)}';
  }

  String _formatDate(BuildContext context, DateTime? date) {
    if (date == null) {
      return 'customer.activity.repair_report.not_available'.tr();
    }
    return DateFormat.yMMMd(
      context.locale.toString(),
    ).add_jm().format(date.toLocal());
  }

  Future<void> _openVideo(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      _showVideoError(context);
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!context.mounted) return;
      if (!opened) _showVideoError(context);
    } on PlatformException {
      if (!context.mounted) return;
      _showVideoError(context);
    }
  }

  void _showVideoError(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('customer.activity.repair_report.video_error'.tr()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'customer.activity.repair_report.title'.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<RepairReportModel>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (snapshot.hasError) {
            return _buildError(context, snapshot.error!);
          }

          final report = snapshot.data;
          if (report == null) {
            return _buildError(
              context,
              StateError('Repair report response was empty'),
            );
          }

          return _buildReport(context, report);
        },
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 36,
            ),
            const SizedBox(height: 12),
            Text(
              'customer.activity.repair_report.load_error'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _retry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.surface,
                minimumSize: const Size(140, 44),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: Text('common.retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReport(BuildContext context, RepairReportModel report) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _ReportSummaryCard(
          orderCode: report.orderCode,
          finalAmount: report.finalAmount,
          completedAt: _formatDate(context, report.completedAt),
          formatCurrency: (amount) => _formatCurrency(context, amount),
        ),
        if (report.workPerformed.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          _TextReportCard(
            title: 'customer.activity.repair_report.work_performed'.tr(),
            content: report.workPerformed,
            icon: Icons.handyman_outlined,
          ),
        ],
        if (report.completionNote.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          _TextReportCard(
            title: 'customer.activity.repair_report.completion_note'.tr(),
            content: report.completionNote,
            icon: Icons.notes_rounded,
          ),
        ],
        if (report.quoteItems.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildQuoteItems(context, report.quoteItems),
        ],
        const SizedBox(height: 14),
        _buildAcceptanceMedia(context, report.acceptanceMedia),
        const SizedBox(height: 14),
        _buildWarranty(context, report),
      ],
    );
  }

  Widget _buildQuoteItems(
    BuildContext context,
    List<RepairReportQuoteItemModel> items,
  ) {
    return _ReportSection(
      title: 'customer.activity.repair_report.work_items'.tr(),
      icon: Icons.receipt_long_outlined,
      children: [
        for (var index = 0; index < items.length; index++) ...[
          if (index > 0) const Divider(height: 20, color: AppColors.border),
          _QuoteItemRow(
            item: items[index],
            formatPrice: (min, max) => _formatPriceRange(context, min, max),
          ),
        ],
      ],
    );
  }

  Widget _buildAcceptanceMedia(
    BuildContext context,
    List<RepairAcceptanceMediaModel> media,
  ) {
    return _ReportSection(
      title: 'customer.activity.repair_report.acceptance_media'.tr(),
      icon: Icons.photo_library_outlined,
      children: media.isEmpty
          ? [
              Text(
                'customer.activity.repair_report.no_media'.tr(),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ]
          : [
              for (var index = 0; index < media.length; index++) ...[
                if (index > 0) const SizedBox(height: 12),
                _AcceptanceMediaCard(
                  media: media[index],
                  index: index + 1,
                  onOpenVideo: (url) => _openVideo(context, url),
                ),
              ],
            ],
    );
  }

  Widget _buildWarranty(BuildContext context, RepairReportModel report) {
    return _ReportSection(
      title: 'customer.activity.repair_report.warranty'.tr(),
      icon: Icons.verified_user_outlined,
      children: [
        _ReportInfoRow(
          label: 'customer.activity.repair_report.warranty_duration'.tr(),
          value: report.warrantyDurationDays == null
              ? 'customer.activity.repair_report.not_available'.tr()
              : 'customer.activity.repair_report.days'.tr(
                  args: ['${report.warrantyDurationDays}'],
                ),
        ),
        const SizedBox(height: 10),
        _ReportInfoRow(
          label: 'customer.activity.repair_report.warranty_start'.tr(),
          value: _formatDate(context, report.warrantyStartAt),
        ),
        const SizedBox(height: 10),
        _ReportInfoRow(
          label: 'customer.activity.repair_report.warranty_end'.tr(),
          value: _formatDate(context, report.warrantyEndAt),
        ),
      ],
    );
  }
}

class _ReportSummaryCard extends StatelessWidget {
  final String orderCode;
  final num? finalAmount;
  final String completedAt;
  final String Function(num amount) formatCurrency;

  const _ReportSummaryCard({
    required this.orderCode,
    required this.finalAmount,
    required this.completedAt,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (orderCode.isNotEmpty) ...[
            Text(
              'customer.activity.repair_report.order_code'.tr(
                args: [orderCode],
              ),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            'customer.activity.repair_report.completed_at'.tr(),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            completedAt,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (finalAmount != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: AppColors.border),
            ),
            Text(
              'customer.activity.repair_report.final_amount'.tr(),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatCurrency(finalAmount!),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReportSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _ReportSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Icon(icon, size: 19, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _TextReportCard extends StatelessWidget {
  final String title;
  final String content;
  final IconData icon;

  const _TextReportCard({
    required this.title,
    required this.content,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return _ReportSection(
      title: title,
      icon: icon,
      children: [
        Text(
          content,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _QuoteItemRow extends StatelessWidget {
  final RepairReportQuoteItemModel item;
  final String Function(num min, num max) formatPrice;

  const _QuoteItemRow({required this.item, required this.formatPrice});

  String _itemTypeLabel() {
    switch (item.itemType.toUpperCase()) {
      case 'LABOR':
        return 'customer.activity.repair_report.labor'.tr();
      case 'PART':
        return 'customer.activity.repair_report.part'.tr();
      default:
        return item.itemType;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.primaryLight.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.build_outlined,
            color: AppColors.primary,
            size: 17,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.itemName,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${_itemTypeLabel()} · ${'customer.activity.repair_report.quantity'.tr(args: ['${item.quantity}'])}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            formatPrice(item.minUnitPrice, item.maxUnitPrice),
            textAlign: TextAlign.end,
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

class _AcceptanceMediaCard extends StatelessWidget {
  final RepairAcceptanceMediaModel media;
  final int index;
  final ValueChanged<String> onOpenVideo;

  const _AcceptanceMediaCard({
    required this.media,
    required this.index,
    required this.onOpenVideo,
  });

  bool get _isVideo {
    final lowerType = media.mediaType.toLowerCase();
    final lowerUrl = media.mediaUrl.toLowerCase();
    return lowerType == 'video' ||
        lowerType.startsWith('video/') ||
        lowerUrl.contains('.mp4') ||
        lowerUrl.contains('.mov') ||
        lowerUrl.contains('.webm');
  }

  @override
  Widget build(BuildContext context) {
    final label = 'customer.activity.repair_report.evidence_number'.tr(
      args: ['$index'],
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (_isVideo)
            InkWell(
              onTap: media.mediaUrl.isEmpty
                  ? null
                  : () => onOpenVideo(media.mediaUrl),
              child: SizedBox(
                height: 190,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.play_circle_outline_rounded,
                      color: AppColors.primary,
                      size: 48,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'customer.activity.repair_report.open_video'.tr(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            AppNetworkImage(
              url: media.mediaUrl,
              width: double.infinity,
              height: 190,
              fit: BoxFit.cover,
            ),
        ],
      ),
    );
  }
}

class _ReportInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReportInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

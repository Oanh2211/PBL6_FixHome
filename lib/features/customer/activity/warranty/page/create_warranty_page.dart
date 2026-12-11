import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/features/customer/activity/model/repair_order_model.dart';
import 'package:fixhome/features/customer/activity/warranty/api/warranty_api_service.dart';
import 'package:fixhome/features/customer/activity/warranty/cubit/create_warranty_cubit.dart';
import 'package:fixhome/features/customer/activity/warranty/cubit/create_warranty_state.dart';
import 'package:fixhome/features/customer/activity/warranty/model/warranty_request_model.dart';
import 'package:fixhome/features/customer/activity/warranty/page/warranty_device_header_card.dart';
import 'package:fixhome/features/customer/activity/warranty/page/warranty_success_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';

class CreateWarrantyPage extends StatelessWidget {
  final RepairOrderModel order;
  final ValueChanged<WarrantyRequestModel>? onCreated;

  const CreateWarrantyPage({
    super.key,
    required this.order,
    this.onCreated,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateWarrantyCubit(WarrantyApiService()),
      child: _CreateWarrantyView(order: order, onCreated: onCreated),
    );
  }
}

class _CreateWarrantyView extends StatefulWidget {
  final RepairOrderModel order;
  final ValueChanged<WarrantyRequestModel>? onCreated;

  const _CreateWarrantyView({
    required this.order,
    this.onCreated,
  });

  @override
  State<_CreateWarrantyView> createState() => _CreateWarrantyViewState();
}

class _CreateWarrantyViewState extends State<_CreateWarrantyView> {
  final TextEditingController _issueController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;

  @override
  void dispose() {
    _issueController.dispose();
    if (_isListening) {
      _speech.stop();
    }
    super.dispose();
  }

  Future<void> _toggleVoice() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _isListening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _isListening = false);
      },
    );

    if (!available) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('customer.activity.warranty.voice_unavailable'.tr()),
        ),
      );
      return;
    }

    setState(() => _isListening = true);
    final localeId =
        context.locale.languageCode == 'vi' ? 'vi_VN' : 'en_US';
    final initialText = _issueController.text.trim();

    await _speech.listen(
      localeId: localeId,
      onResult: (result) {
        final spoken = result.recognizedWords.trim();
        if (spoken.isEmpty) return;
        _issueController.text =
            initialText.isEmpty ? spoken : '$initialText $spoken';
        _issueController.selection = TextSelection.fromPosition(
          TextPosition(offset: _issueController.text.length),
        );
      },
    );
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    await context.read<CreateWarrantyCubit>().uploadMediaFile(
      file: File(picked.path),
      mediaType: 'IMAGE',
    );
  }

  Future<void> _pickVideo() async {
    final picked = await _picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(seconds: 30),
    );
    if (picked == null || !mounted) return;
    await context.read<CreateWarrantyCubit>().uploadMediaFile(
      file: File(picked.path),
      mediaType: 'VIDEO',
    );
  }

  void _onSubmit() {
    final description = _issueController.text.trim();
    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('customer.activity.warranty.issue_required'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    context.read<CreateWarrantyCubit>().submit(
      orderId: widget.order.id,
      issueDescription: description,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tech = widget.order.matchedQuote?.technician;
    final deviceName = widget.order.deviceTypeName?.isNotEmpty == true
        ? widget.order.deviceTypeName!
        : (widget.order.categoryName ??
            'customer.activity.default_category'.tr());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'customer.activity.warranty.create_title'.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocConsumer<CreateWarrantyCubit, CreateWarrantyState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
              ),
            );
          }

          if (state.createdWarranty != null) {
            widget.onCreated?.call(state.createdWarranty!);
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => WarrantySuccessPage(
                  warranty: state.createdWarranty!,
                  order: widget.order,
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          final canAddMoreMedia =
              state.mediaItems.length < CreateWarrantyCubit.maxMediaFiles &&
              !state.isUploadingMedia;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      WarrantyDeviceHeaderCard(
                        deviceName: deviceName,
                        technicianName: tech?.fullName,
                        technicianAvatarUrl: tech?.avatarUrl,
                        technicianRating: tech?.averageRating,
                      ),
                      const SizedBox(height: 14),

                      // Hiện tượng lỗi phát sinh *
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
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
                                  child: RichText(
                                    text: TextSpan(
                                      text:
                                          'customer.activity.warranty.issue_label'
                                              .tr(),
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      children: const [
                                        TextSpan(
                                          text: ' *',
                                          style: TextStyle(
                                            color: AppColors.error,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: _toggleVoice,
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _isListening
                                          ? AppColors.error.withValues(
                                              alpha: 0.12,
                                            )
                                          : AppColors.primaryLight.withValues(
                                              alpha: 0.12,
                                            ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _isListening
                                              ? Icons.stop_rounded
                                              : Icons.mic_none_rounded,
                                          size: 16,
                                          color: _isListening
                                              ? AppColors.error
                                              : AppColors.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _isListening
                                              ? 'customer.activity.warranty.stop_voice'
                                                  .tr()
                                              : 'customer.activity.warranty.voice'
                                                  .tr(),
                                          style: TextStyle(
                                            color: _isListening
                                                ? AppColors.error
                                                : AppColors.primary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _issueController,
                              maxLines: 4,
                              minLines: 3,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13.5,
                                height: 1.45,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    'customer.activity.warranty.issue_hint'
                                        .tr(),
                                hintStyle: const TextStyle(
                                  color: AppColors.textHint,
                                  fontSize: 13.5,
                                ),
                                filled: true,
                                fillColor: AppColors.background,
                                contentPadding: const EdgeInsets.all(12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Hình ảnh / Video thực tế sự cố
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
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
                                  child: Text(
                                    'customer.activity.warranty.media_title'
                                        .tr(),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  'customer.activity.warranty.media_limit'.tr(),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (state.isUploadingMedia)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'customer.activity.warranty.uploading_media'
                                          .tr(),
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                ...List.generate(state.mediaItems.length, (
                                  index,
                                ) {
                                  final item = state.mediaItems[index];
                                  final isVideo =
                                      item.remoteMedia.mediaType
                                          .toUpperCase() ==
                                      'VIDEO';
                                  return Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          width: 92,
                                          height: 92,
                                          color: AppColors.surfaceMuted,
                                          child: isVideo
                                              ? const Center(
                                                  child: Icon(
                                                    Icons.videocam_rounded,
                                                    color: AppColors.primary,
                                                    size: 32,
                                                  ),
                                                )
                                              : Image.file(
                                                  item.localFile,
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: GestureDetector(
                                          onTap: () => context
                                              .read<CreateWarrantyCubit>()
                                              .removeMediaAt(index),
                                          child: Container(
                                            width: 22,
                                            height: 22,
                                            decoration: BoxDecoration(
                                              color: AppColors.textPrimary
                                                  .withValues(alpha: 0.7),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                                if (canAddMoreMedia) ...[
                                  _MediaPickerTile(
                                    icon: Icons.camera_alt_outlined,
                                    iconColor: AppColors.primary,
                                    bgColor: AppColors.primaryLight.withValues(
                                      alpha: 0.1,
                                    ),
                                    title:
                                        'customer.activity.warranty.take_photo'
                                            .tr(),
                                    subtitle:
                                        'customer.activity.warranty.take_photo_hint'
                                            .tr(),
                                    onTap: _pickImage,
                                  ),
                                  _MediaPickerTile(
                                    icon: Icons.videocam_outlined,
                                    iconColor: const Color(0xFFEA580C),
                                    bgColor: const Color(0xFFFFF7ED),
                                    title:
                                        'customer.activity.warranty.record_video'
                                            .tr(),
                                    subtitle:
                                        'customer.activity.warranty.record_video_hint'
                                            .tr(),
                                    onTap: _pickVideo,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Submit Button
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (state.isSubmitting || state.isUploadingMedia)
                          ? null
                          : _onSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.primaryLight
                            .withValues(alpha: 0.5),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: state.isSubmitting
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'customer.activity.warranty.submitting'.tr(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              'customer.activity.warranty.submit_btn'.tr(),
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MediaPickerTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MediaPickerTile({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 96,
        height: 92,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: iconColor.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: iconColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

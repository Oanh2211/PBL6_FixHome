import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:fixhome/common/constants/app_color.dart';
import 'package:fixhome/common/network/dio_client.dart';
import 'package:fixhome/features/customer/home/booking/api/booking_api.dart';
import 'package:fixhome/features/customer/home/booking/api/booking_media_api.dart';
import 'package:fixhome/features/customer/home/booking/cubit/booking_cubit.dart';
import 'package:fixhome/features/customer/home/booking/cubit/booking_state.dart';
import 'package:fixhome/features/customer/home/booking/pages/booking_location_page.dart';
import 'package:fixhome/features/customer/home/booking/pages/widget/booking_media_picker.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/api/new_device_request_api.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/cubit/new_device_request_cubit.dart';
import 'package:fixhome/features/customer/home/booking_newdevice/page/new_device_schedule_contact_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';

class NewDeviceBookingPage extends StatelessWidget {
  final int categoryId;
  final String categoryName;
  final String initialDeviceName;

  const NewDeviceBookingPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.initialDeviceName,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => BookingCubit(
            bookingApi: BookingApi(dio: DioClient.instance),
            mediaApi: BookingMediaApi(dio: DioClient.instance),
          ),
        ),
        BlocProvider(
          create: (_) => NewDeviceRequestCubit(NewDeviceRequestApi()),
        ),
      ],
      child: _NewDeviceDetailsPage(
        categoryId: categoryId,
        categoryName: categoryName,
        initialDeviceName: initialDeviceName,
      ),
    );
  }
}

class _NewDeviceDetailsPage extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final String initialDeviceName;

  const _NewDeviceDetailsPage({
    required this.categoryId,
    required this.categoryName,
    required this.initialDeviceName,
  });

  @override
  State<_NewDeviceDetailsPage> createState() => _NewDeviceDetailsPageState();
}

class _NewDeviceDetailsPageState extends State<_NewDeviceDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _deviceController;
  late final TextEditingController _descriptionController;
  final SpeechToText _speech = SpeechToText();
  final List<XFile> _selectedFiles = [];
  bool _speechAvailable = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _deviceController = TextEditingController(text: widget.initialDeviceName);
    _descriptionController = TextEditingController(
      text: context.read<BookingCubit>().state.issueDescription,
    );
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (mounted) setState(() => _isListening = status == 'listening');
        },
        onError: (error) => debugPrint('Speech error: ${error.errorMsg}'),
      );
      if (mounted) setState(() => _speechAvailable = available);
    } catch (error) {
      debugPrint('Speech initialization error: $error');
    }
  }

  Future<void> _toggleSpeech() async {
    if (!_speechAvailable) {
      _showMessage('customer.booking.voice_unavailable'.tr());
      return;
    }
    if (_isListening) {
      await _speech.stop();
      return;
    }
    await _speech.listen(
      // ignore: deprecated_member_use
      localeId: context.locale.toLanguageTag(),
      onResult: (result) {
        _descriptionController.text = result.recognizedWords;
        _descriptionController.selection = TextSelection.collapsed(
          offset: _descriptionController.text.length,
        );
        context.read<BookingCubit>().updateDescription(result.recognizedWords);
      },
    );
  }

  Future<void> _selectFile(XFile file, String mediaType) async {
    final bookingCubit = context.read<BookingCubit>();
    if (_selectedFiles.length >= 5 || bookingCubit.state.isUploading) {
      if (_selectedFiles.length >= 5) {
        _showMessage('customer.booking.media_limit'.tr());
      }
      return;
    }

    setState(() => _selectedFiles.add(file));
    await bookingCubit.uploadMedia(File(file.path), mediaType: mediaType);
    if (!mounted) return;

    if (bookingCubit.state.status == BookingStatus.failure) {
      setState(() => _selectedFiles.remove(file));
      _showMessage('customer.booking.upload_error'.tr());
    }
  }

  void _removeFile(int index) {
    final media = context.read<BookingCubit>().state.mediaList;
    if (index < media.length) {
      context.read<BookingCubit>().removeMedia(media[index].id);
    }
    setState(() => _selectedFiles.removeAt(index));
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    final bookingCubit = context.read<BookingCubit>();
    bookingCubit.updateDescription(_descriptionController.text.trim());
    final requestCubit = context.read<NewDeviceRequestCubit>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: bookingCubit),
            BlocProvider.value(value: requestCubit),
          ],
          child: BookingLocationPage(
            categoryId: widget.categoryId,
            deviceTypeId: 0,
            categoryName: widget.categoryName,
            deviceName: _deviceController.text.trim(),
            nextPageBuilder: () => BlocProvider.value(
              value: requestCubit,
              child: NewDeviceScheduleContactPage(
                categoryId: widget.categoryId,
                categoryName: widget.categoryName,
                deviceName: _deviceController.text.trim(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _speech.stop();
    _deviceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('customer.new_device.details_title'.tr()),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: BlocBuilder<BookingCubit, BookingState>(
        builder: (context, state) => Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _section(
                      title: 'customer.new_device.device_name'.tr(),
                      child: TextFormField(
                        controller: _deviceController,
                        textInputAction: TextInputAction.next,
                        decoration: _inputDecoration(
                          'customer.new_device.device_name_hint'.tr(),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'customer.new_device.device_name_required'.tr()
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: IgnorePointer(
                        ignoring: state.isUploading,
                        child: BookingMediaPicker(
                          selectedFiles: _selectedFiles,
                          onSelected: _selectFile,
                          onRemove: _removeFile,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _section(
                      title: 'customer.new_device.issue_title'.tr(),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 5,
                            maxLength: 500,
                            textInputAction: TextInputAction.newline,
                            decoration: _inputDecoration(
                              'customer.booking.description_hint'.tr(),
                            ),
                            onChanged: context
                                .read<BookingCubit>()
                                .updateDescription,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'customer.booking.description_required'.tr()
                                : null,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed: state.isUploading || _isListening
                                  ? null
                                  : _toggleSpeech,
                              icon: Icon(
                                _isListening ? Icons.mic : Icons.mic_none,
                                color: _isListening
                                    ? AppColors.error
                                    : AppColors.primary,
                              ),
                              label: Text(
                                _isListening
                                    ? 'customer.booking.stop_voice'.tr()
                                    : 'customer.booking.voice'.tr(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (state.isUploading)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: LinearProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: state.isUploading || _isListening
                        ? null
                        : _continue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('customer.booking.continue'.tr()),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Container(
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
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.surfaceMuted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }
}

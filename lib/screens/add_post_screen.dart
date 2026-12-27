import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/location_service.dart';
import '../services/post_service.dart';
import '../theme/app_theme.dart';
import '../widgets/star_rating_input.dart';
import '../widgets/ui_kit.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key, required this.onPosted});

  /// Dipanggil setelah post tersimpan: pindah ke Beranda dan refresh feed.
  final VoidCallback onPosted;

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  static const _ratingLabels = [
    'Kurang',
    'Biasa',
    'Lumayan',
    'Enak banget',
    'Juara',
  ];

  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();

  /// 0 = pilih foto, 1 = isi detail dan lokasi.
  int _step = 0;
  File? _imageFile;
  int _rating = 5;
  double? _lat;
  double? _lng;
  bool _checkingAccess = false;
  bool _fetchingLocation = false;
  bool _submitting = false;
  String? _locationError;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1280,
      );
      if (picked == null || !mounted) return;
      setState(() => _imageFile = File(picked.path));
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        source == ImageSource.camera
            ? 'Kamera tidak dapat dibuka. Periksa izin kamera lalu coba lagi.'
            : 'Galeri tidak dapat dibuka. Coba lagi.',
      );
    }
  }

  String _locationFailureMessage(LocationException error) =>
      switch (error.issue) {
        LocationIssue.timeout => 'Sinyal GPS lemah. Coba lagi di area terbuka.',
        LocationIssue.serviceDisabled =>
          'GPS mati. Aktifkan layanan lokasi lalu coba lagi.',
        LocationIssue.permissionDenied =>
          'Izin lokasi ditolak. Aktifkan izin untuk mengambil lokasi.',
        LocationIssue.permissionDeniedForever =>
          'Izin lokasi ditolak permanen. Buka pengaturan aplikasi.',
        LocationIssue.unknown => 'Gagal mengambil lokasi. Coba lagi.',
      };

  Future<void> _fetchLocation() async {
    if (_fetchingLocation) return;
    setState(() {
      _fetchingLocation = true;
      _locationError = null;
      _lat = null;
      _lng = null;
    });
    LocationIssue? dialogIssue;
    try {
      final position = await LocationService.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _lat = position.latitude;
        _lng = position.longitude;
      });
    } on LocationException catch (error) {
      if (!mounted) return;
      setState(() => _locationError = _locationFailureMessage(error));
      if (error.issue == LocationIssue.serviceDisabled ||
          error.issue == LocationIssue.permissionDeniedForever) {
        dialogIssue = error.issue;
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _locationError = 'Gagal mengambil lokasi. Coba lagi.');
    } finally {
      if (mounted) setState(() => _fetchingLocation = false);
    }
    if (!mounted) return;
    if (dialogIssue == LocationIssue.serviceDisabled) {
      await _showLocationServiceDialog();
    } else if (dialogIssue == LocationIssue.permissionDeniedForever) {
      await _showAppSettingsDialog();
    }
  }

  Future<void> _goToDetailStep() async {
    if (_imageFile == null || _submitting || _checkingAccess) return;
    FocusScope.of(context).unfocus();
    setState(() => _checkingAccess = true);
    LocationAccess? access;
    try {
      access = await LocationService.checkAccess();
    } catch (_) {
      if (mounted) _showMessage('Gagal memeriksa layanan lokasi. Coba lagi.');
    } finally {
      if (mounted) setState(() => _checkingAccess = false);
    }
    if (!mounted || access == null) return;
    switch (access) {
      case LocationAccess.serviceDisabled:
        await _showLocationServiceDialog();
      case LocationAccess.permissionDeniedForever:
        await _showAppSettingsDialog();
      case LocationAccess.permissionDenied:
        _showMessage('Izin lokasi diperlukan untuk melanjutkan.');
      case LocationAccess.granted:
        setState(() => _step = 1);
        if (_lat == null || _lng == null) {
          unawaited(_fetchLocation());
        }
    }
  }

  Future<void> _showSettingsDialog({
    required String title,
    required String message,
    required Future<bool> Function() openSettings,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await openSettings();
            },
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }

  Future<void> _showLocationServiceDialog() {
    return _showSettingsDialog(
      title: 'Aktifkan Lokasi',
      message:
          'GPS sedang mati. Aktifkan layanan lokasi di pengaturan HP supaya '
          'lokasi tempat makan bisa diambil otomatis.',
      openSettings: LocationService.openLocationSettings,
    );
  }

  Future<void> _showAppSettingsDialog() {
    return _showSettingsDialog(
      title: 'Aktifkan Izin Lokasi',
      message:
          'Izin lokasi ditolak permanen. Buka pengaturan aplikasi, lalu '
          'aktifkan izin Lokasi untuk Jurnal Tempat Makan.',
      openSettings: LocationService.openAppSettings,
    );
  }

  void _backToPhotoStep() {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    setState(() => _step = 0);
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _namaCtrl.clear();
    _deskripsiCtrl.clear();
    setState(() {
      _step = 0;
      _imageFile = null;
      _rating = 5;
      _lat = null;
      _lng = null;
      _locationError = null;
      _checkingAccess = false;
      _fetchingLocation = false;
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final image = _imageFile;
    if (image == null) {
      _showMessage('Tambahkan foto makanan dulu, dari kamera atau galeri.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_lat == null || _lng == null) {
      _showMessage(
        _fetchingLocation
            ? 'Masih mengambil lokasi GPS. Tunggu sebentar.'
            : 'Lokasi GPS belum didapat. Tekan "Coba Lagi" di kartu lokasi.',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await PostService.createPost(
        imageFile: image,
        namaTempat: _namaCtrl.text.trim(),
        deskripsi: _deskripsiCtrl.text.trim(),
        rating: _rating,
        lat: _lat!,
        lng: _lng!,
      );
      if (!mounted) return;
      _resetForm();
      _showMessage('Rekomendasi berhasil dibagikan.');
      widget.onPosted();
    } catch (error) {
      if (!mounted) return;
      _showMessage('Gagal membagikan: ${describePostError(error)}');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _imageFile == null ? 0 : _step;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(step),
            _StepProgress(step: step),
            Expanded(child: step == 0 ? _buildPhotoStep() : _buildDetailStep()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int step) {
    final showBack = step == 1;
    return Container(
      height: 52,
      padding: EdgeInsets.only(left: showBack ? 10 : 16, right: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (showBack) ...[
            AppBackButton(onPressed: _backToPhotoStep),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: Text(
              'Tambah Rekomendasi',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.headingSection,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoStep() {
    final image = _imageFile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        _PhotoPreview(image: image),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppOutlinedButton(
                label: 'Kamera',
                icon: Icons.photo_camera_outlined,
                height: 46,
                onPressed: _submitting
                    ? null
                    : () => _pickImage(ImageSource.camera),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppOutlinedButton(
                label: 'Galeri',
                icon: Icons.photo_library_outlined,
                height: 46,
                onPressed: _submitting
                    ? null
                    : () => _pickImage(ImageSource.gallery),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.pastelCream,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Tips: Gunakan cahaya natural agar warna makanan terlihat lebih '
            'segar dan akurat.',
            style: AppText.captionSmall.copyWith(color: AppColors.textPrimary),
          ),
        ),
        const SizedBox(height: 12),
        AppPrimaryButton(
          label: 'Lanjut',
          loadingLabel: 'Memeriksa lokasi...',
          loading: _checkingAccess,
          onPressed: image == null || _submitting || _checkingAccess
              ? null
              : _goToDetailStep,
        ),
      ],
    );
  }

  Widget _buildDetailStep() {
    final image = _imageFile!;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          _ThumbnailPreviewCard(image: image, onReplace: _backToPhotoStep),
          const SizedBox(height: 12),
          _LabeledInput(
            label: 'Nama Tempat',
            child: TextFormField(
              controller: _namaCtrl,
              enabled: !_submitting,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              style: AppText.bodyRegular.copyWith(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Contoh: Kopi Tukies Ubud',
              ),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Nama tempat wajib diisi.';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Rating (1–5)',
                style: AppText.captionMeta.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                constraints: const BoxConstraints(minHeight: 46),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderInput),
                ),
                child: Row(
                  children: [
                    IgnorePointer(
                      ignoring: _submitting,
                      child: StarRatingInput(
                        rating: _rating,
                        onChanged: (value) => setState(() => _rating = value),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_rating / 5',
                            textAlign: TextAlign.right,
                            style: AppText.captionMeta.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            _ratingLabels[_rating - 1],
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.captionMeta.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _LabeledInput(
            label: 'Review Singkat',
            child: TextFormField(
              controller: _deskripsiCtrl,
              enabled: !_submitting,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              style: AppText.bodyRegular.copyWith(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Ceritakan rasa dan suasananya...',
                constraints: BoxConstraints(minHeight: 78),
              ),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Review singkat wajib diisi.';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 12),
          _GpsStatusCard(
            loading: _fetchingLocation,
            error: _locationError,
            lat: _lat,
            lng: _lng,
            actionEnabled: !_submitting && !_fetchingLocation,
            onRefresh: _fetchLocation,
          ),
          const SizedBox(height: 12),
          AppPrimaryButton(
            label: 'Posting Rekomendasi',
            loadingLabel: 'Menyimpan...',
            loading: _submitting,
            onPressed: _submitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final detailStep = step == 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 13),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 16,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Langkah ${step + 1} dari 2',
                    style: AppText.captionMeta,
                  ),
                ),
                Text(
                  detailStep ? 'Detail & Lokasi' : 'Pilih Foto Makanan',
                  style: AppText.captionSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 4,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth * (detailStep ? 1.0 : 0.5);
                  return Stack(
                    children: [
                      const Positioned.fill(
                        child: ColoredBox(color: AppColors.borderInput),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: width,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.image});

  final File? image;

  @override
  Widget build(BuildContext context) {
    final selected = image;
    if (selected == null) {
      return CustomPaint(
        foregroundPainter: const DashedBorderPainter(
          color: AppColors.borderInput,
          radius: 16,
          strokeWidth: 1.5,
          dashLength: 6,
          gapLength: 5,
        ),
        child: AspectRatio(
          aspectRatio: 326 / 226,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ColoredBox(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.pastelBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_camera_outlined,
                        size: 24,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada foto dipilih',
                      textAlign: TextAlign.center,
                      style: AppText.titleCard,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ambil foto baru atau pilih dari galeri',
                      textAlign: TextAlign.center,
                      style: AppText.captionSmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 326 / 226,
        child: Image.file(
          selected,
          fit: BoxFit.cover,
          semanticLabel: 'Pratinjau foto makanan',
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: AppColors.background,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.broken_image_outlined,
                    size: 32,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Foto tidak dapat ditampilkan. Pilih ulang.',
                    textAlign: TextAlign.center,
                    style: AppText.captionSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThumbnailPreviewCard extends StatelessWidget {
  const _ThumbnailPreviewCard({required this.image, required this.onReplace});

  final File image;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 63,
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      decoration: appCardDecoration(radius: 12, shadow: false),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 60,
              height: 45,
              child: Image.file(
                image,
                fit: BoxFit.cover,
                semanticLabel: 'Thumbnail foto makanan',
                errorBuilder: (context, error, stackTrace) => const ColoredBox(
                  color: AppColors.background,
                  child: Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Foto makanan siap',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.captionMeta,
                ),
                const SizedBox(height: 2),
                Text(
                  'Foto terpilih · 4:3',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.captionSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Ganti foto',
            excludeSemantics: true,
            child: Tooltip(
              message: 'Ganti foto',
              excludeFromSemantics: true,
              child: Material(
                type: MaterialType.transparency,
                child: InkResponse(
                  onTap: onReplace,
                  radius: 22,
                  customBorder: const StadiumBorder(),
                  child: SizedBox(
                    height: 44,
                    child: Center(
                      widthFactor: 1,
                      child: Container(
                        height: 26,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.subtle,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.refresh_rounded,
                              size: 12,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Ganti',
                              style: AppText.captionSmall.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledInput extends StatelessWidget {
  const _LabeledInput({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppText.captionMeta.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _GpsStatusCard extends StatelessWidget {
  const _GpsStatusCard({
    required this.loading,
    required this.error,
    required this.lat,
    required this.lng,
    required this.actionEnabled,
    required this.onRefresh,
  });

  final bool loading;
  final String? error;
  final double? lat;
  final double? lng;
  final bool actionEnabled;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final hasCoords = lat != null && lng != null;
    final success = !loading && error == null && hasCoords;
    final failed = !loading && !success;

    Widget info;
    if (success) {
      info = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Lokasi berhasil diambil',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.captionMeta,
          ),
          const SizedBox(height: 1),
          Text(
            '${lat!.toStringAsFixed(4)}, ${lng!.toStringAsFixed(4)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.captionSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    } else if (failed) {
      info = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Lokasi belum didapat',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.captionMeta,
          ),
          const SizedBox(height: 1),
          Text(
            error ?? 'Gagal mengambil lokasi. Coba lagi.',
            style: AppText.captionSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    } else {
      info = Text(
        'Mengambil lokasi GPS...',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppText.captionMeta,
      );
    }

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          color: AppColors.pastelBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              if (loading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              else if (success)
                Container(
                  width: 16,
                  height: 16,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 12,
                    color: AppColors.inverse,
                  ),
                )
              else
                const Icon(
                  Icons.error_outline_rounded,
                  size: 16,
                  color: AppColors.destructive,
                ),
              const SizedBox(width: 8),
              Expanded(child: info),
              if (success || failed) ...[
                const SizedBox(width: 4),
                _GpsTextAction(
                  label: success ? 'Perbarui' : 'Coba Lagi',
                  tooltip: success
                      ? 'Perbarui lokasi GPS'
                      : 'Coba ambil lokasi lagi',
                  onPressed: actionEnabled ? onRefresh : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GpsTextAction extends StatelessWidget {
  const _GpsTextAction({
    required this.label,
    required this.tooltip,
    required this.onPressed,
  });

  final String label;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            tapTargetSize: MaterialTapTargetSize.padded,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: AppText.captionMeta.copyWith(
              fontWeight: FontWeight.w600,
              color: onPressed == null
                  ? AppColors.textMuted
                  : AppColors.textPrimary,
              decoration: TextDecoration.underline,
              decorationColor: onPressed == null
                  ? AppColors.textMuted
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

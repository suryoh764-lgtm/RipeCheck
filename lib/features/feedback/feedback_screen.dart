import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/app_logger.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/repositories/auth_repository.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _fruitController = TextEditingController();
  final _correctionController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _fruitController.dispose();
    _correctionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    if (_fruitController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan masukkan nama buah')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      final currentUser = await AuthRepository().loadCurrentUser();
      final docId = DateTime.now().millisecondsSinceEpoch.toString();

      await FirebaseFirestore.instance.collection('feedbacks').doc(docId).set({
        'id': docId,
        'userId': currentUser?.id ?? '',
        'userEmail': currentUser?.email ?? '',
        'fruitName': _fruitController.text.trim(),
        'correction': _correctionController.text.trim(),
        'notes': _notesController.text.trim(),
        'createdAt': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terima kasih! Umpan balik Anda tersimpan dan membantu meningkatkan akurasi.'),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    } catch (e, stackTrace) {
      AppLogger.error('Gagal menyimpan umpan balik ke Firestore', e, stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim umpan balik: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Beri Umpan Balik'),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            Text(
              'Bantu Tingkatkan Akurasi Model',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Jika hasil deteksi kematangan kurang tepat, kirimkan koreksi agar sistem pembelajaran dapat diperbaiki.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            AppTextField(
              controller: _fruitController,
              label: 'Nama Buah',
              hintText: 'Misal: Pisang Cavendish, Apel Fuji',
            ),
            const SizedBox(height: AppSpacing.md),

            AppTextField(
              controller: _correctionController,
              label: 'Status Kematangan yang Sebenarnya',
              hintText: 'Misal: Seharusnya Terlalu Matang',
            ),
            const SizedBox(height: AppSpacing.md),

            AppTextField(
              controller: _notesController,
              label: 'Catatan Tambahan (Opsional)',
              hintText: 'Deskripsikan kondisi fisik, warna, atau tekstur buah...',
              maxLines: 4,
            ),
            const SizedBox(height: AppSpacing.xl),

            AppButton(
              text: 'Kirim Umpan Balik',
              icon: Icons.send_rounded,
              isLoading: _isSubmitting,
              onPressed: _submitFeedback,
            ),
          ],
        ),
      ),
    );
  }
}

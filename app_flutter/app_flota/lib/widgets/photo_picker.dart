import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_theme.dart';
import '../theme/fleet_palette.dart';

class PhotoPicker extends StatelessWidget {
  const PhotoPicker({
    super.key,
    required this.photoBytes,
    required this.onPick,
    required this.onRemove,
  });

  final Uint8List? photoBytes;
  final void Function(ImageSource) onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    if (photoBytes != null) {
      return Container(
        decoration: FleetDecor.whiteCard(),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.memory(
                  photoBytes!,
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 14,
                  right: 14,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.52),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: FleetPalette.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: FleetPalette.successSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.image_rounded,
                      color: FleetPalette.success,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Evidencia lista', style: FleetText.body),
                        const SizedBox(height: 2),
                        Text(
                          'Puedes cambiarla o eliminarla antes de enviar.',
                          style: FleetText.bodyMuted.copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: FleetDecor.whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: FleetPalette.blue100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.add_a_photo_rounded,
                  color: FleetPalette.blue700,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Adjunta una evidencia', style: FleetText.body),
                    const SizedBox(height: 2),
                    Text(
                      'Toma una foto o usa una imagen de la galeria.',
                      style: FleetText.bodyMuted.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _PhotoActionButton(
                  icon: Icons.camera_alt_rounded,
                  label: 'Camara',
                  color: FleetPalette.blue700,
                  background: FleetPalette.blue100,
                  onTap: () {
                    AppHaptics.light();
                    onPick(ImageSource.camera);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PhotoActionButton(
                  icon: Icons.photo_library_rounded,
                  label: 'Galeria',
                  color: FleetPalette.cyan,
                  background: FleetPalette.cyanSoft,
                  onTap: () {
                    AppHaptics.light();
                    onPick(ImageSource.gallery);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoActionButton extends StatelessWidget {
  const _PhotoActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                style: FleetText.body.copyWith(color: color, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

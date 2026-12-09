import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/onboarding/widgets/onboarding_illustrations.dart';

class OnboardingChip {
  const OnboardingChip(this.icon, this.label);

  final IconData icon;
  final String label;
}

class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.gradient,
    required this.illustration,
    this.chips = const [],
  });

  final String title;
  final String description;

  /// Two colours of the diagonal background gradient.
  final List<Color> gradient;

  /// Builds the artwork. [motion] loops from 0 to 1 and drives its animation.
  final Widget Function(Animation<double> motion) illustration;

  /// Short feature tags shown under the description. The last slide shows the
  /// "don't show again" switch in this space instead.
  final List<OnboardingChip> chips;
}

abstract final class OnboardingSlides {
  static final List<OnboardingSlide> all = [
    OnboardingSlide(
      title: 'Selamat datang di Tanampedia',
      description:
          'Belajar berkebun jadi lebih seru bersama komunitas pekebun, '
          'di Android maupun di web.',
      gradient: const [BaseColors.primary600, BaseColors.primary800],
      illustration: (motion) => WelcomeIllustration(motion: motion),
      chips: const [
        OnboardingChip(Icons.menu_book_rounded, 'Katalog'),
        OnboardingChip(Icons.view_in_ar_rounded, 'ARboretum'),
        OnboardingChip(Icons.forum_rounded, 'Forum'),
      ],
    ),
    OnboardingSlide(
      title: 'Kenali tanamanmu',
      description:
          'Jelajahi katalog ratusan ribu tanaman, lengkap dengan panduan '
          'cahaya, kelembapan, dan perawatannya.',
      gradient: const [BaseColors.primary500, BaseColors.primary700],
      illustration: (motion) => CatalogIllustration(motion: motion),
      chips: const [
        OnboardingChip(Icons.wb_sunny_rounded, 'Cahaya'),
        OnboardingChip(Icons.water_drop_rounded, 'Kelembapan'),
        OnboardingChip(Icons.grass_rounded, 'Perawatan'),
      ],
    ),
    OnboardingSlide(
      title: 'Lihat dulu di ruanganmu',
      description:
          'Putar model 3D tanaman, lalu tempatkan di ruangan lewat AR '
          'dengan ukuran yang mendekati aslinya.',
      gradient: const [BaseColors.primary700, BaseColors.primary900],
      illustration: (motion) => ArIllustration(motion: motion),
      chips: const [
        OnboardingChip(Icons.threed_rotation_rounded, 'Putar 360°'),
        OnboardingChip(Icons.straighten_rounded, 'Skala asli'),
        OnboardingChip(Icons.camera_alt_rounded, 'Kamera AR'),
      ],
    ),
    OnboardingSlide(
      title: 'Tumbuh dan raih PediaPoint',
      description:
          'Tanya di forum, jawab kuis harian, dan catat jurnal tanamanmu. '
          'Setiap aktivitas menambah poin dan menaikkan peringkat.',
      gradient: const [BaseColors.primary600, BaseColors.primary900],
      illustration: (motion) => CommunityIllustration(motion: motion),
    ),
  ];
}

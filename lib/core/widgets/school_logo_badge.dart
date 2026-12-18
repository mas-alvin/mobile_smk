import 'package:material_ui/material_ui.dart';

/// Badge logo resmi SMK Al-Mujtama' di dalam lingkaran putih sesuai Stitch header.
class SchoolLogoBadge extends StatelessWidget {
  const SchoolLogoBadge({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.11),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Image.asset(
        'assets/images/logo_al_mujtama.png',
        fit: BoxFit.contain,
        cacheWidth: 160,
        gaplessPlayback: true,
      ),
    );
  }
}

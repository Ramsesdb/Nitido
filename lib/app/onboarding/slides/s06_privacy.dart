import 'package:flutter/material.dart';
import 'package:nitido/app/onboarding/theme/v3_tokens.dart';
import 'package:nitido/app/onboarding/widgets/v3_slide_template.dart';

class Slide06Privacy extends StatelessWidget {
  const Slide06Privacy({super.key, required this.onNext, this.onSkip});

  final VoidCallback onNext;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return V3SlideTemplate(
      primaryLabel: 'Siguiente',
      onPrimary: onNext,
      onSecondary: onSkip,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tu privacidad es prioridad',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: V3Tokens.spaceMd),
          Text(
            'Cómo manejamos tus datos.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: V3Tokens.space24),
          const _PrivacyBullet(
            icon: Icons.phone_android,
            title: 'En tu teléfono',
            body:
                'Los avisos se leen aquí. Si inicias sesión, tus movimientos se copian a tu cuenta en la nube (Firebase, de Google).',
          ),
          const SizedBox(height: V3Tokens.space16),
          const _PrivacyBullet(
            icon: Icons.filter_alt_outlined,
            title: 'Solo tus bancos',
            body:
                'Android le entrega a Nitido los avisos de todas las apps, pero solo lee los de los bancos que elijas. Nada se anota sin que lo confirmes.',
          ),
          const SizedBox(height: V3Tokens.space16),
          const _PrivacyBullet(
            icon: Icons.auto_awesome_outlined,
            title: 'La IA es opcional',
            body:
                'Está apagada hasta que la actives. Entonces, lo que necesite (por ejemplo, el texto de un aviso) va al proveedor de IA que elijas. Los avisos que mencionan claves o códigos no se envían.',
          ),
          const SizedBox(height: V3Tokens.space16),
          const _PrivacyBullet(
            icon: Icons.lock_outline,
            title: 'Sin anuncios',
            body:
                'No compartimos tu información con anunciantes. Si la app falla, envía un informe a Google; puedes apagarlo en Más > Ajustes generales.',
          ),
        ],
      ),
    );
  }
}

class _PrivacyBullet extends StatelessWidget {
  const _PrivacyBullet({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: V3Tokens.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(V3Tokens.radiusMd),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: V3Tokens.accent, size: 20),
        ),
        const SizedBox(width: V3Tokens.space16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:el_salvador_app/core/theme/app_colors.dart';
import 'package:el_salvador_app/core/theme/app_spacing.dart';
import 'package:el_salvador_app/core/theme/app_typography.dart';
import 'package:el_salvador_app/domain/entities/place_entity.dart';

class DiscoverySwipeCard extends StatefulWidget {
  final PlaceEntity place;
  final VoidCallback onSwipeRight;
  final VoidCallback onSwipeLeft;
  final bool isTopCard;

  const DiscoverySwipeCard({
    super.key,
    required this.place,
    required this.onSwipeRight,
    required this.onSwipeLeft,
    this.isTopCard = true,
  });

  @override
  State<DiscoverySwipeCard> createState() => _DiscoverySwipeCardState();
}

class _DiscoverySwipeCardState extends State<DiscoverySwipeCard>
    with SingleTickerProviderStateMixin {
  Offset _position = Offset.zero;
  late AnimationController _ctrl;
  late Animation<Offset> _anim;
  bool _isDragging = false;
  static const double _threshold = 120.0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppSpacing.animNormal);
    _ctrl.addListener(() {
      if (mounted) setState(() => _position = _anim.value);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double get _progress => (_position.dx / _threshold).clamp(-1.0, 1.0);

  void _onPanStart(DragStartDetails d) { _ctrl.stop(); _isDragging = true; }

  void _onPanUpdate(DragUpdateDetails d) {
    if (!_isDragging) return;
    setState(() => _position += d.delta);
  }

  void _onPanEnd(DragEndDetails d) {
    _isDragging = false;
    final v = d.velocity.pixelsPerSecond.dx;
    if (_position.dx.abs() > _threshold || v.abs() > 800) {
      _animateOff(_position.dx > 0 || v > 800);
    } else {
      _anim = Tween(begin: _position, end: Offset.zero)
          .animate(CurvedAnimation(parent: _ctrl, curve: AppSpacing.curveDefault));
      _ctrl.forward(from: 0);
    }
  }

  void _animateOff(bool right) {
    final w = MediaQuery.of(context).size.width;
    _anim = Tween(begin: _position, end: Offset(right ? w * 1.5 : -w * 1.5, _position.dy))
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward(from: 0).then((_) {
      HapticFeedback.mediumImpact();
      right ? widget.onSwipeRight() : widget.onSwipeLeft();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isTopCard) return _card(false);
    return GestureDetector(
      onPanStart: _onPanStart, onPanUpdate: _onPanUpdate, onPanEnd: _onPanEnd,
      child: Transform.translate(
        offset: _position,
        child: Transform.rotate(angle: _progress * 0.4, child: _card(true)),
      ),
    );
  }

  Widget _card(bool interactive) {
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppSpacing.borderRadiusXl,
          boxShadow: AppColors.shadowMedium,
        ),
        child: ClipRRect(
          borderRadius: AppSpacing.borderRadiusXl,
          child: Stack(fit: StackFit.expand, children: [
            CachedNetworkImage(
              imageUrl: widget.place.imageUrl, fit: BoxFit.cover, memCacheWidth: 800,
              placeholder: (_, __) => Container(color: AppColors.shimmerBase),
              errorWidget: (_, __, ___) => Container(
                color: AppColors.surfaceVariant,
                child: const Icon(Icons.landscape_rounded, size: 64, color: AppColors.textTertiary),
              ),
            ),
            const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.heroOverlay)),
            if (interactive && _progress.abs() > 0.3) _stamp(),
            Positioned(bottom: 0, left: 0, right: 0, child: _content()),
          ]),
        ),
      ),
    );
  }

  Widget _stamp() {
    final like = _progress > 0;
    final op = (_progress.abs() - 0.3).clamp(0.0, 0.7);
    return Positioned(
      top: 60, left: like ? 30 : null, right: like ? null : 30,
      child: Opacity(
        opacity: op,
        child: Transform.rotate(
          angle: like ? -0.3 : 0.3,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: like ? AppColors.success : AppColors.error, width: 4),
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            child: Text(like ? '¡ME GUSTA!' : 'NOPE',
              style: AppTypography.displayMedium.copyWith(
                color: like ? AppColors.success : AppColors.error, fontWeight: FontWeight.w900)),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    final p = widget.place;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.9), borderRadius: AppSpacing.borderRadiusSm),
          child: Text(p.category, style: AppTypography.badge),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(p.name, style: AppTypography.headlineLarge.copyWith(color: Colors.white, height: 1.1),
          maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          const Icon(Icons.star_rounded, color: AppColors.accent, size: 18),
          const SizedBox(width: 4),
          Text(p.rating.toStringAsFixed(1), style: AppTypography.rating.copyWith(color: Colors.white)),
          const SizedBox(width: 4),
          Text('(${p.reviewCount})', style: AppTypography.bodySmall.copyWith(color: Colors.white70)),
          const Spacer(),
          const Icon(Icons.location_on_rounded, color: Colors.white70, size: 16),
          const SizedBox(width: 4),
          Flexible(child: Text(p.department,
            style: AppTypography.bodySmall.copyWith(color: Colors.white70), overflow: TextOverflow.ellipsis)),
        ]),
        const SizedBox(height: AppSpacing.md),
        Text(p.description, style: AppTypography.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.85)),
          maxLines: 3, overflow: TextOverflow.ellipsis),
        if (p.tags.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs,
            children: p.tags.take(4).map((t) => Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2), borderRadius: AppSpacing.borderRadiusSm,
                border: Border.all(color: Colors.white.withValues(alpha: 0.3))),
              child: Text(t, style: AppTypography.labelSmall.copyWith(color: Colors.white)),
            )).toList()),
        ],
      ]),
    );
  }
}

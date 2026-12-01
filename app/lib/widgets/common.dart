import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';

class Surface extends StatelessWidget {
  const Surface({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        elevation: 1.5,
        shadowColor: AppColors.purple.withOpacity(.18),
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key, this.big = false});
  final LabStatus status;
  final bool big;
  @override
  Widget build(BuildContext context) {
    final c = status.color;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: big ? 14 : 10, vertical: big ? 8 : 5),
      decoration: BoxDecoration(color: c.withOpacity(.12), borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(status.icon, size: big ? 18 : 14, color: c),
        const SizedBox(width: 6),
        Text(status.label,
            style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: big ? 14 : 12)),
      ]),
    );
  }
}

class LiveDot extends StatefulWidget {
  const LiveDot({super.key});
  @override
  State<LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween<double>(begin: .3, end: 1).animate(_c),
        child: Container(
          width: 9,
          height: 9,
          decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle),
        ),
      );
}

class LabCard extends StatelessWidget {
  const LabCard({super.key, required this.lab, required this.favorite, required this.onTap});
  final Lab lab;
  final bool favorite;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Surface(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: AppColors.purpleLight, borderRadius: BorderRadius.circular(14)),
              child: Icon(lab.icon, color: AppColors.purple),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(lab.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.ink)),
                  ),
                  if (favorite)
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(Icons.favorite_rounded, size: 14, color: Colors.pinkAccent),
                    ),
                ]),
                const SizedBox(height: 2),
                Text('${lab.room} · Lantai ${lab.floor}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ]),
            ),
            const SizedBox(width: 8),
            StatusBadge(lab.status),
          ]),
          if (lab.occupancy > 0) const SizedBox(height: 14),
          if (lab.occupancy > 0) Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: lab.ratio,
                  minHeight: 8,
                  backgroundColor: AppColors.purpleLight,
                  color: lab.status.color,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('${lab.occupancy}/${lab.capacity}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink, fontSize: 13)),
          ]),
          if (lab.activity != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(lab.activity!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
            ),
        ]),
      );
}

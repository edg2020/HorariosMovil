import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class AppColors {
  static const navy = Color(0xFF0B1B3F);
  static const blue = Color(0xFF0B63CE);
  static const yellow = Color(0xFFFFD000);
  static const bg = Color(0xFFF5F7FA);
  static const border = Color(0xFFD9DFE8);
  static const muted = Color(0xFF6B7280);
  static const weekendBg = Color(0xFFF1F4F8);
  static const fillerBg = Color(0xFFDDE3EC);
  static const disabledText = Color(0xFFB8C0CC);
}

class MyApp extends StatelessWidget {
  const MyApp({key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Marcos Zaragoza',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue),
      ),
      home: const DiasMoscososScreen(),
    );
  }
}

const _months = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
  'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
];
const _weekdaysHeader = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
const _weekdaysShort = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
const _monthsShort = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

class DiasMoscososScreen extends StatefulWidget {
  const DiasMoscososScreen({key});

  @override
  State<DiasMoscososScreen> createState() => _DiasMoscososScreenState();
}

class _DiasMoscososScreenState extends State<DiasMoscososScreen> {
  static const int maxDays = 6; // viene de tu backend en la app real

  final DateTime _today = _day(DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  final Set<DateTime> _selected = {};

  bool _isAvailable(DateTime d) =>
      d.weekday < DateTime.saturday && !d.isBefore(_today);

  void _toggle(DateTime d) {
    setState(() {
      if (_selected.contains(d)) {
        _selected.remove(d);
      } else if (_selected.length < maxDays) {
        _selected.add(d);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ya has seleccionado el máximo de días.')),
        );
      }
    });
  }

  void _changeMonth(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  void _send() {
    // TODO: enviar _selected a tu API
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Solicitud enviada (${_selected.length} días)')),
    );
    setState(_selected.clear);
  }

  @override
  Widget build(BuildContext context) {
    final sorted = _selected.toList()..sort();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _TopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TIEMPO PERSONAL',
                      style: TextStyle(
                        color: AppColors.blue,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Días moscosos',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Selecciona los días de libre disposición que quieres solicitar.',
                      style: TextStyle(color: AppColors.muted, fontSize: 15),
                    ),
                    const SizedBox(height: 20),
                    _CalendarCard(
                      month: _month,
                      today: _today,
                      selected: _selected,
                      isAvailable: _isAvailable,
                      onToggle: _toggle,
                      onPrev: () => _changeMonth(-1),
                      onNext: () => _changeMonth(1),
                      onToday: () => setState(
                          () => _month = DateTime(_today.year, _today.month)),
                    ),
                    const SizedBox(height: 16),
                    _SummaryCard(selected: _selected.length, max: maxDays),
                    const SizedBox(height: 16),
                    _SelectionCard(
                      days: sorted,
                      onRemove: (d) => setState(() => _selected.remove(d)),
                      onSend: _selected.isEmpty ? null : _send,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Top bar ─────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () {}, // Scaffold.of(context).openDrawer()
            icon: const Icon(Icons.menu, color: AppColors.navy),
          ),
          const Spacer(),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.blue, width: 2),
            ),
            alignment: Alignment.center,
            child: const Text('MZ',
                style: TextStyle(
                    color: AppColors.blue, fontWeight: FontWeight.w900)),
          ),
          const Spacer(),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.notifications_none,
                size: 20, color: AppColors.navy),
          ),
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Text('MZ',
                style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Calendar ─────────────────────────

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({
    required this.month,
    required this.today,
    required this.selected,
    required this.isAvailable,
    required this.onToggle,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
  });

  final DateTime month;
  final DateTime today;
  final Set<DateTime> selected;
  final bool Function(DateTime) isAvailable;
  final ValueChanged<DateTime> onToggle;
  final VoidCallback onPrev, onNext, onToday;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final offset = DateTime(month.year, month.month, 1).weekday - 1;
    final totalCells = ((offset + daysInMonth) / 7).ceil() * 7;
    final rows = totalCells ~/ 7;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Cabecera: mes + navegación
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CALENDARIO',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_months[month.month - 1]}\n${month.year}',
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
                _NavButton(icon: Icons.chevron_left, onTap: onPrev),
                const SizedBox(width: 8),
                _NavButton(label: 'Hoy', onTap: onToday),
                const SizedBox(width: 8),
                _NavButton(icon: Icons.chevron_right, onTap: onNext),
              ],
            ),
          ),
          // Cabecera de días de la semana
          Container(
            decoration: const BoxDecoration(
              color: AppColors.weekendBg,
              border: Border.symmetric(
                horizontal: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                for (final d in _weekdaysHeader)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Center(
                        child: Text(
                          d,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Rejilla
          for (var r = 0; r < rows; r++)
            Row(
              children: [
                for (var c = 0; c < 7; c++)
                  Expanded(child: _buildCell(r * 7 + c, offset, daysInMonth)),
              ],
            ),
          // Leyenda
          const Padding(
            padding: EdgeInsets.all(14),
            child: Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                _LegendItem(color: AppColors.yellow, label: 'Seleccionado'),
                _LegendItem(color: AppColors.blue, label: 'Hoy'),
                _LegendItem(color: AppColors.fillerBg, label: 'No disponible'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(int index, int offset, int daysInMonth) {
    const line = BorderSide(color: AppColors.border, width: 0.8);
    const border = Border(right: line, bottom: line);
    const height = 46.0;

    final dayNumber = index - offset + 1;

    // Huecos antes del día 1 (blancos) y después del último (grises)
    if (dayNumber < 1) {
      return Container(
          height: height,
          decoration: const BoxDecoration(color: Colors.white, border: border));
    }
    if (dayNumber > daysInMonth) {
      return Container(
          height: height,
          decoration:
              const BoxDecoration(color: AppColors.fillerBg, border: border));
    }

    final date = DateTime(month.year, month.month, dayNumber);
    final available = isAvailable(date);
    final isSelected = selected.contains(date);
    final isToday = date == today;
    final isWeekend = date.weekday >= DateTime.saturday;

    Color bg = Colors.white;
    Color textColor = AppColors.navy;
    if (isWeekend) bg = AppColors.weekendBg;
    if (!available) textColor = AppColors.disabledText;
    if (isToday) textColor = AppColors.blue;
    if (isSelected) {
      bg = AppColors.yellow;
      textColor = AppColors.navy;
    }

    return InkWell(
      onTap: available ? () => onToggle(date) : null,
      child: Container(
        height: height,
        padding: const EdgeInsets.fromLTRB(8, 8, 0, 0),
        decoration: BoxDecoration(color: bg, border: border),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$dayNumber',
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: isSelected || isToday
                    ? FontWeight.w800
                    : FontWeight.w600,
              ),
            ),
            if (isToday)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 14),
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                      color: AppColors.blue, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({this.icon, this.label, required this.onTap});
  final IconData? icon;
  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 40,
        constraints: const BoxConstraints(minWidth: 40),
        padding: label != null
            ? const EdgeInsets.symmetric(horizontal: 14)
            : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: icon != null
            ? Icon(icon, size: 20, color: AppColors.navy)
            : Text(label!,
                style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      ],
    );
  }
}

// ───────────────────────── Resumen ─────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.selected, required this.max});
  final int selected;
  final int max;

  @override
  Widget build(BuildContext context) {
    final remaining = max - selected;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_today_outlined,
                color: AppColors.navy, size: 22),
          ),
          const SizedBox(height: 24),
          const Text('Días disponibles',
              style: TextStyle(color: Color(0xFFB4BDD0), fontSize: 14)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$remaining',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Text('de $max',
                  style: const TextStyle(
                      color: Color(0xFFB4BDD0), fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: selected / max,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.12),
              valueColor: const AlwaysStoppedAnimation(AppColors.yellow),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Has seleccionado $selected ${selected == 1 ? 'día' : 'días'}.',
            style: const TextStyle(color: Color(0xFFB4BDD0), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Tu selección ─────────────────────────

class _SelectionCard extends StatelessWidget {
  const _SelectionCard({
    required this.days,
    required this.onRemove,
    required this.onSend,
  });

  final List<DateTime> days;
  final ValueChanged<DateTime> onRemove;
  final VoidCallback? onSend;

  String _format(DateTime d) =>
      '${_weekdaysShort[d.weekday - 1]}, ${d.day} ${_monthsShort[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Tu selección',
                  style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w800)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F0FC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${days.length}',
                    style: const TextStyle(
                        color: AppColors.blue,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (days.isEmpty)
            CustomPaint(
              painter: _DashedRRectPainter(),
              child: const SizedBox(
                width: double.infinity,
                height: 110,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        color: AppColors.disabledText, size: 22),
                    SizedBox(height: 10),
                    Text('Aún no has seleccionado ningún día.',
                        style:
                            TextStyle(color: AppColors.muted, fontSize: 13)),
                  ],
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in days)
                  InputChip(
                    label: Text(_format(d)),
                    labelStyle: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                    backgroundColor: const Color(0xFFFFF6CC),
                    side: BorderSide.none,
                    onDeleted: () => onRemove(d),
                  ),
              ],
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: onSend,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.yellow,
                foregroundColor: AppColors.navy,
                disabledBackgroundColor: AppColors.yellow.withOpacity(0.55),
                disabledForegroundColor: AppColors.navy.withOpacity(0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Enviar solicitud',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  SizedBox(width: 8),
                  Icon(Icons.chevron_right, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(12)));
    final paint = Paint()
      ..color = const Color(0xFFC3CBD8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
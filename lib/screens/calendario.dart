import 'package:flutter/material.dart';
import 'package:horariosmovil/services/api_solicitud.dart';
import 'package:horariosmovil/theme/colors.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({Key? key, this.onSolicitudCreada}) : super(key: key);

  final VoidCallback? onSolicitudCreada;

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  static const int _initialPage = 1200;

  static const List<String> _months = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  static const List<String> _weekdays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  final DateTime _today = _dateOnly(DateTime.now());
  late final DateTime _baseMonth = DateTime(_today.year, _today.month);
  late final PageController _pageController =
      PageController(initialPage: _initialPage);
  final TextEditingController _motivoController = TextEditingController();

  late DateTime _focusedMonth = _baseMonth;
  final Set<DateTime> _selectedDays = {};
  bool _mostrandoMotivo = false;
  bool _enviando = false;
  final int _idCurso = 1;

  @override
  void dispose() {
    _pageController.dispose();
    _motivoController.dispose();
    super.dispose();
  }

  DateTime _monthForPage(int page) =>
      DateTime(_baseMonth.year, _baseMonth.month + (page - _initialPage));

  void _toggleDay(DateTime day) {
    final d = _dateOnly(day);
    setState(() {
      if (_selectedDays.contains(d)) {
        _selectedDays.remove(d);
      } else {
        _selectedDays.add(d);
      }
    });
  }

  void _abrirMotivo() {
    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona al menos un día')),
      );
      return;
    }
    setState(() => _mostrandoMotivo = true);
  }

  Future<void> _enviarSolicitud() async {
    if (_enviando) return;
    final motivo = _motivoController.text.trim();
    if (_selectedDays.isEmpty || motivo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona días e indica un motivo')),
      );
      return;
    }

    setState(() => _enviando = true);
    try {
      final fechas = _selectedDays.toList()..sort();
      final res = await ApiSolicitud.enviarSolicitud(_idCurso, fechas, motivo)
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      if (res.status) {
        _motivoController.clear();
        setState(() {
          _selectedDays.clear();
          _mostrandoMotivo = false;
        });
        widget.onSolicitudCreada?.call();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.mensaje)),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sorted = _selectedDays.toList()..sort((a, b) => a.compareTo(b));

    return Column(
      children: [
        _buildHeader(),
        _buildWeekdayRow(),
        SizedBox(
          height: 6 * 52.0,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (page) =>
                setState(() => _focusedMonth = _monthForPage(page)),
            itemBuilder: (_, page) => _buildMonthGrid(_monthForPage(page)),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: sorted.isEmpty
              ? const Center(child: Text('Elige días en el calendario'))
              : ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: sorted.length,
                  itemBuilder: (_, i) {
                    final d = sorted[i];
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.event_available,
                          color: AppColors.blue),
                      title: Text('${d.day}/${d.month}/${d.year}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => _toggleDay(d),
                      ),
                    );
                  },
                ),
        ),
        if (_mostrandoMotivo)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                TextField(
                  controller: _motivoController,
                  decoration: const InputDecoration(
                    labelText: 'Motivo',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _enviando ? null : _enviarSolicitud,
                    child: Text(_enviando ? 'Enviando...' : 'Enviar solicitud'),
                  ),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _abrirMotivo,
                child: const Text('Crear solicitud'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _pageController.previousPage(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
            ),
          ),
          Text(
            '${_months[_focusedMonth.month - 1]} ${_focusedMonth.year}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _pageController.nextPage(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayRow() {
    return Row(
      children: _weekdays
          .map(
            (d) => Expanded(
              child: Center(
                child: Text(d,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildMonthGrid(DateTime month) {
    final scheme = Theme.of(context).colorScheme;
    final leading = DateTime(month.year, month.month, 1).weekday - 1;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisExtent: 52,
      ),
      itemCount: 42,
      itemBuilder: (_, index) {
        final dayNumber = index - leading + 1;
        if (dayNumber < 1 || dayNumber > daysInMonth) {
          return const SizedBox.shrink();
        }

        final date = DateTime(month.year, month.month, dayNumber);
        final isSelected = _selectedDays.contains(date);
        final isToday = date == _today;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _toggleDay(date),
          child: Center(
            child: Container(
              width: 40,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? scheme.primary : null,
                border: isToday && !isSelected
                    ? Border.all(color: scheme.primary, width: 1.5)
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                '$dayNumber',
                style: TextStyle(
                  color: isSelected ? scheme.onPrimary : AppColors.navy,
                  fontWeight: isSelected || isToday ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

class Event {
  final String title;
  final TimeOfDay? time;
  const Event(this.title, [this.time]);
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({Key? key}) : super(key: key);

  @override
  State<CalendarioScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarioScreen> {
  static const int _initialPage = 1200;

  static const List<String> _months = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
  ];

  static const List<String> _weekdays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  final DateTime _today = _dateOnly(DateTime.now());

  late final DateTime _baseMonth =
      DateTime(_today.year, _today.month);

  late final PageController _pageController =
      PageController(initialPage: _initialPage);

  late DateTime _focusedMonth = _baseMonth;
  late DateTime _selectedDay = _today;

  final Map<DateTime, List<Event>> _events = {};

  // Controlador del username
  final TextEditingController _usernameController =
      TextEditingController();

  String _username = '';

  DateTime _monthForPage(int page) =>
      DateTime(_baseMonth.year, _baseMonth.month + (page - _initialPage));

  List<Event> _eventsOf(DateTime day) =>
      _events[_dateOnly(day)] ?? const [];

  void _goToToday() {
    setState(() {
      _selectedDay = _today;
    });

    _pageController.animateToPage(
      _initialPage,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _changeUsername() async {
    _usernameController.text = _username;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nombre de usuario'),
        content: TextField(
          controller: _usernameController,
          autofocus: true,
          textCapitalization: TextCapitalization.none,
          decoration: const InputDecoration(
            labelText: 'Username',
            hintText: 'Introduce tu username',
            prefixIcon: Icon(Icons.person),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final username = _usernameController.text.trim();

              if (username.isEmpty) return;

              Navigator.pop(ctx, username);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (result != null) {
      setState(() {
        _username = result;
      });
    }
  }

  Future<void> _addEvent() async {
    final controller = TextEditingController();
    TimeOfDay? time;

    final result = await showDialog<Event>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(
            'Nuevo evento · ${_selectedDay.day} '
            '${_months[_selectedDay.month - 1]}',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Título',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.access_time),
                label: Text(
                  time == null ? 'Añadir hora' : time!.format(ctx),
                ),
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: ctx,
                    initialTime: TimeOfDay.now(),
                  );

                  if (picked != null) {
                    setLocal(() => time = picked);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = controller.text.trim();

                if (title.isEmpty) return;

                Navigator.pop(ctx, Event(title, time));
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    controller.dispose();

    if (result != null) {
      setState(() {
        _events.putIfAbsent(
          _dateOnly(_selectedDay),
          () => [],
        ).add(result);
      });
    }
  }

  void _deleteEvent(Event e) {
    setState(() {
      final key = _dateOnly(_selectedDay);

      _events[key]?.remove(e);

      if (_events[key]?.isEmpty ?? false) {
        _events.remove(key);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _eventsOf(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario'),
        actions: [
          IconButton(
            tooltip: 'Usuario',
            icon: const Icon(Icons.person),
            onPressed: _changeUsername,
          ),
          IconButton(
            tooltip: 'Hoy',
            icon: const Icon(Icons.today),
            onPressed: _goToToday,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_username.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  const Icon(Icons.account_circle),
                  const SizedBox(width: 8),
                  Text('Usuario: $_username'),
                ],
              ),
            ),
          _buildHeader(),
          _buildWeekdayRow(),
          SizedBox(
            height: 6 * 52.0,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (page) {
                setState(() {
                  _focusedMonth = _monthForPage(page);
                });
              },
              itemBuilder: (_, page) =>
                  _buildMonthGrid(_monthForPage(page)),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: selectedEvents.isEmpty
                ? const Center(
                    child: Text('Sin eventos para este día'),
                  )
                : ListView.builder(
                    itemCount: selectedEvents.length,
                    itemBuilder: (_, i) {
                      final e = selectedEvents[i];

                      return Dismissible(
                        key: ObjectKey(e),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) => _deleteEvent(e),
                        child: ListTile(
                          leading: const Icon(Icons.event),
                          title: Text(e.title),
                          subtitle: e.time == null
                              ? null
                              : Text(e.time!.format(context)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEvent,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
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
            '${_months[_focusedMonth.month - 1]} '
            '${_focusedMonth.year}',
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
                child: Text(
                  d,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildMonthGrid(DateTime month) {
    final scheme = Theme.of(context).colorScheme;

    final leading =
        DateTime(month.year, month.month, 1).weekday - 1;

    final daysInMonth =
        DateTime(month.year, month.month + 1, 0).day;

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisExtent: 52,
      ),
      itemCount: 42,
      itemBuilder: (_, index) {
        final dayNumber = index - leading + 1;

        if (dayNumber < 1 || dayNumber > daysInMonth) {
          return const SizedBox.shrink();
        }

        final date =
            DateTime(month.year, month.month, dayNumber);

        final isSelected = date == _selectedDay;
        final isToday = date == _today;
        final hasEvents = _eventsOf(date).isNotEmpty;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _selectedDay = date;
            });
          },
          child: Center(
            child: Container(
              width: 40,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? scheme.primary : null,
                border: isToday && !isSelected
                    ? Border.all(
                        color: scheme.primary,
                        width: 1.5,
                      )
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$dayNumber',
                    style: TextStyle(
                      color: isSelected
                          ? scheme.onPrimary
                          : null,
                      fontWeight:
                          isToday ? FontWeight.bold : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasEvents
                          ? (isSelected
                              ? scheme.onPrimary
                              : scheme.primary)
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
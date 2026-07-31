import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pengingatsederhana/models/reminder.dart';

class ReminderListSection extends StatelessWidget {
  const ReminderListSection({
    super.key,
    required this.filter,
    required this.onFilterChanged,
    required this.groupedReminders,
    required this.onToggleStatus,
    required this.onDeleteReminder,
    required this.onEditReminder,
    this.onAddReminder,
  });

  final String filter;
  final ValueChanged<String> onFilterChanged;
  final List<MapEntry<String, List<Reminder>>> groupedReminders;
  final ValueChanged<Reminder> onToggleStatus;
  final ValueChanged<Reminder> onDeleteReminder;
  final ValueChanged<Reminder> onEditReminder;
  final VoidCallback? onAddReminder;

  static const _tabs = ['Semua', 'Aktif', 'Selesai'];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tab filters
        Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colors.outlineVariant),
            ),
          ),
          child: Row(
            children: _tabs.map((tab) {
              final isSelected = filter == tab;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onFilterChanged(tab),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      border: isSelected
                          ? Border(
                              bottom: BorderSide(
                                color: colors.primary,
                                width: 2,
                              ),
                            )
                          : null,
                    ),
                    child: Text(
                      tab,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),

        if (groupedReminders.isEmpty)
          _EmptyState(filter: filter, onAddTap: onAddReminder ?? () => onFilterChanged('Semua'))
        else
          ...groupedReminders.map((group) => _DateGroup(
                date: group.key,
                reminders: group.value,
                onToggle: onToggleStatus,
                onDelete: onDeleteReminder,
                onEdit: onEditReminder,
              )),
      ],
    );
  }
}

class _DateGroup extends StatelessWidget {
  const _DateGroup({
    required this.date,
    required this.reminders,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  final String date;
  final List<Reminder> reminders;
  final ValueChanged<Reminder> onToggle;
  final ValueChanged<Reminder> onDelete;
  final ValueChanged<Reminder> onEdit;

  String _formatGroupDate(String dateStr) {
    final d = DateTime.tryParse('${dateStr}T00:00:00');
    if (d == null) return dateStr;
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final tomorrowNorm = todayNorm.add(const Duration(days: 1));
    if (d.isAtSameMomentAs(todayNorm)) return 'Hari Ini';
    if (d.isAtSameMomentAs(tomorrowNorm)) return 'Besok';
    return DateFormat('EEEE, d MMMM', 'id_ID').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final sorted = List<Reminder>.from(reminders)
      ..sort((a, b) => a.time.compareTo(b.time));

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Text(
                  _formatGroupDate(date).toUpperCase(),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Expanded(child: SizedBox()),
                Text(
                  '${sorted.length}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          ...sorted.map((reminder) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _ReminderCard(
                  reminder: reminder,
                  onToggle: () => onToggle(reminder),
                  onDelete: () => onDelete(reminder),
                  onEdit: () => onEdit(reminder),
                ),
              )),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.reminder,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  final Reminder reminder;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  Color _priorityColor(ReminderPriority p) {
    switch (p) {
      case ReminderPriority.rendah:
        return const Color(0xFF65A30D);
      case ReminderPriority.sedang:
        return const Color(0xFFD97706);
      case ReminderPriority.tinggi:
        return const Color(0xFFDC2626);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = _priorityColor(reminder.priority);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Opacity(
        opacity: reminder.completed ? 0.6 : 1.0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Circular check button
              GestureDetector(
                onTap: onToggle,
                child: Container(
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: reminder.completed
                        ? colors.primary
                        : Colors.transparent,
                    border: Border.all(
                      color: reminder.completed
                          ? colors.primary
                          : colors.outlineVariant,
                      width: 2,
                    ),
                  ),
                  child: reminder.completed
                      ? Icon(Icons.check, size: 12, color: colors.onPrimary)
                      : null,
                ),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            reminder.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: reminder.completed
                                  ? colors.onSurfaceVariant
                                  : colors.onSurface,
                              decoration: reminder.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (reminder.note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 12, top: 4),
                        child: Text(
                          reminder.note,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (reminder.time.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 12, top: 4),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, size: 12, color: colors.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text(
                              reminder.time,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // Actions (edit, delete)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionButton(
                    icon: Icons.edit_outlined,
                    onTap: onEdit,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  _ActionButton(
                    icon: Icons.delete_outline,
                    onTap: onDelete,
                    color: const Color(0xFFC0392B),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.onTap,
    required this.color,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.filter,
    required this.onAddTap,
  });

  final String filter;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF30363D)
                    : const Color(0xFFE2DAC9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.calendar_month_outlined,
                color: colors.onSurfaceVariant,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada pengingat',
              style: GoogleFonts.spaceGrotesk(
                color: colors.onSurfaceVariant,
                fontSize: 18,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              filter == 'Selesai'
                  ? 'Belum ada pengingat yang diselesaikan'
                  : 'Mulai tambahkan pengingat pertamamu',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            if (filter != 'Selesai') ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onAddTap,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Tambah Pengingat'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

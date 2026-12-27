import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../core/photos/private_photo.dart';
import '../../../../core/utils/extensions.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../../domain/entities/tracker_event.dart';
import '../bloc/events_bloc.dart';
import '../utils/localized_tracker_event.dart';
import 'delete_alerts_dialog.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key, required this.deleteAlerts});

  final Future<void> Function(List<String>) deleteAlerts;

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final _search = TextEditingController();
  DateTime? _date;
  String _status = 'active';
  String _kind = '';

  void _confirmDelete(Iterable<String> ids) {
    // Snapshot the exact results before live updates can change the list.
    final confirmed = List<String>.unmodifiable(ids);
    if (confirmed.isEmpty) return;
    FocusScope.of(context).unfocus();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          DeleteAlertsDialog(ids: confirmed, deleteAlerts: widget.deleteAlerts),
    );
  }

  bool _matches(TrackerEventEntity item) {
    if (_kind.isNotEmpty && item.type != _kind) return false;
    return switch (_status) {
      'all' => true,
      'active' => item.status != 'archived',
      _ => item.status == _status,
    };
  }

  @override
  void initState() {
    super.initState();
    context.read<EventsBloc>().add(const EventsSubscriptionRequested());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(1970),
      lastDate: now,
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  void _clear() {
    _search.clear();
    setState(() {
      _date = null;
      _status = 'active';
      _kind = '';
    });
  }

  Future<void> _refresh() async {
    final bloc = context.read<EventsBloc>();
    bloc.add(const EventsSubscriptionRequested());
    await bloc.stream.where((state) => !state.isLoading).take(1).drain<void>();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<EventsBloc, EventsState>(
    listenWhen: (previous, next) => !previous.updateFailed && next.updateFailed,
    listener: (context, state) =>
        context.showErrorSnackBar(context.l10n.eventUpdateError),
    builder: (context, state) {
      final l = context.l10n;
      final query = _search.text.trim().toLowerCase();
      final active =
          query.isNotEmpty ||
          _date != null ||
          _status != 'active' ||
          _kind.isNotEmpty;
      String name(TrackerEventEntity event) =>
          state.vehicles[event.vehicleId]?.name ??
          event.vehicleName ??
          l.vehicle;
      final items = state.events
          .where(
            (item) =>
                _matches(item) &&
                name(item).toLowerCase().contains(query) &&
                (_date == null ||
                    DateUtils.isSameDay(item.occurredAt.toLocal(), _date)),
          )
          .toList();
      final unread = [
        for (final item in items)
          if (!item.isRead && item.status != 'archived') item.id,
      ];
      return Scaffold(
        appBar: AppBar(
          title: Text(l.events),
          actions: [
            if (items.isNotEmpty)
              IconButton(
                tooltip: '${l.clearEventResults} (${items.length})',
                onPressed: () => _confirmDelete(items.map((item) => item.id)),
                icon: Badge.count(
                  count: items.length,
                  child: const Icon(Icons.delete_sweep_outlined),
                ),
              ),
            if (unread.isNotEmpty)
              IconButton(
                tooltip: l.markEventsRead,
                onPressed: () =>
                    context.read<EventsBloc>().add(EventReadRequested(unread)),
                icon: const Icon(Icons.done_all),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: l.searchVehicles,
                          isDense: true,
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: MaterialLocalizations.of(
                                    context,
                                  ).deleteButtonTooltip,
                                  onPressed: () => setState(_search.clear),
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: l.eventDate,
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_month_outlined),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _EventFilter(
                        label: l.eventStatus,
                        value: _status,
                        options: {
                          'all': l.allEventStatuses,
                          'active': l.activeEvents,
                          'new': l.unreadEvents,
                          'read': l.readEvents,
                          'archived': l.archivedEvents,
                        },
                        onChanged: (value) => setState(() => _status = value),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _EventFilter(
                        label: l.eventType,
                        value: _kind,
                        options: {
                          '': l.allEventTypes,
                          'geofence_enter': l.geofenceEnterEventTitle,
                          'geofence_exit': l.geofenceExitEventTitle,
                        },
                        onChanged: (value) => setState(() => _kind = value),
                      ),
                    ),
                  ],
                ),
              ),
              if (active)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (_date != null)
                        InputChip(
                          label: Text(
                            MaterialLocalizations.of(
                              context,
                            ).formatShortDate(_date!),
                          ),
                          onPressed: _pickDate,
                          onDeleted: () => setState(() => _date = null),
                        ),
                      TextButton(
                        onPressed: _clear,
                        child: Text(l.clearEventFilters),
                      ),
                    ],
                  ),
                ),
              if (state.loadFailed)
                ListTile(
                  title: Text(l.eventsError),
                  trailing: TextButton(
                    onPressed: _refresh,
                    child: Text(l.retry),
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      if (items.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: state.isLoading
                                ? const CircularProgressIndicator()
                                : state.loadFailed
                                ? const SizedBox.shrink()
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.notifications_none,
                                        size: 44,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        active
                                            ? l.noMatchingEvents
                                            : l.noTrackerEvents,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                          sliver: SliverList.builder(
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final event = items[index];
                              return _EventTile(
                                key: ValueKey(event.id),
                                event: event,
                                onDelete: () => _confirmDelete([event.id]),
                                name: name(event),
                                vehicle: state.vehicles[event.vehicleId],
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _EventFilter extends StatelessWidget {
  const _EventFilter({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: label,
    initialValue: value,
    onSelected: onChanged,
    itemBuilder: (_) => [
      for (final entry in options.entries)
        CheckedPopupMenuItem(
          value: entry.key,
          checked: entry.key == value,
          child: Text(entry.value),
        ),
    ],
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        suffixIcon: const Icon(Icons.expand_more),
      ),
      child: Text(
        options[value]!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ),
  );
}

class _EventTile extends StatelessWidget {
  final VoidCallback onDelete;
  final TrackerEventEntity event;
  final String name;
  final VehicleEntity? vehicle;

  const _EventTile({
    super.key,
    required this.event,
    required this.onDelete,
    required this.name,
    required this.vehicle,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final content = localizedTrackerEvent(l, event, vehicleName: name);
    final archived = event.status == 'archived';
    final photo = vehicle?.imageUrls.firstOrNull;
    final location = event.location;
    final fallback = Icon(
      Icons.directions_car_outlined,
      color: colors.onPrimaryContainer,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      color: event.isRead
          ? null
          : colors.primaryContainer.withValues(alpha: .35),
      child: ExpansionTile(
        key: PageStorageKey(event.id),
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsetsDirectional.only(start: 12, end: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        expandedAlignment: AlignmentDirectional.centerStart,
        onExpansionChanged: (open) {
          if (open && !archived && !event.isRead) {
            context.read<EventsBloc>().add(EventReadRequested([event.id]));
          }
        },
        leading: Badge(
          isLabelVisible: !archived && !event.isRead,
          backgroundColor: colors.primary,
          child: ClipOval(
            child: Container(
              width: 42,
              height: 42,
              color: colors.primaryContainer,
              child: photo == null
                  ? fallback
                  : PrivatePhoto(
                      imageUrl: photo,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => fallback,
                      errorWidget: (_, _, _) => fallback,
                    ),
            ),
          ),
        ),
        title: Text(
          name,
          semanticsLabel: event.isRead ? name : '$name, ${l.unreadEvent}',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: event.isRead ? FontWeight.w500 : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                content.title.isEmpty ? l.events : content.title,
                ?event.geofenceName,
              ].join(' · '),
            ),
            Text(
              event.occurredAt.localizedDateTime(context),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Flexible(
                  child: Text(
                    l.eventDetails,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
                const Icon(Icons.unfold_more, size: 16),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: archived ? l.restoreEvent : l.archiveEvent,
              icon: Icon(
                archived ? Icons.unarchive_outlined : Icons.archive_outlined,
              ),
              onPressed: () => context.read<EventsBloc>().add(
                archived
                    ? EventReadRequested([event.id])
                    : EventArchiveRequested(event.id),
              ),
            ),
            IconButton(
              tooltip: l.deleteEvent,
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: colors.error),
            ),
          ],
        ),
        children: [
          const Divider(),
          if (content.message.isNotEmpty) Text(content.message),
          if (location != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SelectionArea(
                child: Text('${location.latitude}, ${location.longitude}'),
              ),
            ),
          if (vehicle != null)
            TextButton.icon(
              onPressed: () => context.pushNamed(
                RouteConstants.vehicleDetailName,
                pathParameters: {'id': event.vehicleId},
              ),
              icon: const Icon(Icons.directions_car_outlined),
              label: Text(l.vehicleDetails),
            )
          else if (location == null && content.message.isEmpty)
            Text(l.noEventDetails),
        ],
      ),
    );
  }
}

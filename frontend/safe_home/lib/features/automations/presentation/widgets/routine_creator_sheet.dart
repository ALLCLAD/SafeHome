import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/safe_text_field.dart';
import '../../../dashboard/domain/entities/device.dart';
import '../../../dashboard/presentation/providers/devices_notifier.dart';
import '../../../dashboard/presentation/widgets/device_visuals.dart';
import '../../domain/entities/routine.dart';
import '../../domain/entities/routine_action_catalog.dart';
import '../../domain/usecases/create_routine_usecase.dart';
import '../providers/routines_notifier.dart';

/// Ouvre le créateur de routine, éventuellement pré-rempli sur un équipement.
Future<void> showRoutineCreatorSheet(
  BuildContext context, {
  int? initialDeviceId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => RoutineCreatorSheet(initialDeviceId: initialDeviceId),
  );
}

enum _TriggerKind { time, sensor }

/// Formulaire « QUAND … ALORS … ». L'état de saisie est local ;
/// l'enregistrement est délégué à [RoutinesNotifier].
class RoutineCreatorSheet extends ConsumerStatefulWidget {
  const RoutineCreatorSheet({super.key, this.initialDeviceId});

  final int? initialDeviceId;

  @override
  ConsumerState<RoutineCreatorSheet> createState() =>
      _RoutineCreatorSheetState();
}

class _RoutineCreatorSheetState extends ConsumerState<RoutineCreatorSheet> {
  final _nameController = TextEditingController();
  _TriggerKind _triggerKind = _TriggerKind.time;
  TimeOfDay _time = const TimeOfDay(hour: 22, minute: 0);
  int? _sensorId;
  late int? _deviceId = widget.initialDeviceId;
  int _optionIndex = 0;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit(Device device, Device? sensor) async {
    final options = RoutineActionCatalog.optionsFor(device);
    final RoutineTrigger trigger = _triggerKind == _TriggerKind.time
        ? TimeTrigger(hour: _time.hour, minute: _time.minute)
        : RoutineActionCatalog.triggerFor(sensor!);

    setState(() {
      _submitting = true;
      _error = null;
    });
    final error = await ref
        .read(routinesNotifierProvider.notifier)
        .create(
          RoutineDraft(
            name: _nameController.text,
            trigger: trigger,
            action: options[_optionIndex].action,
          ),
        );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _submitting = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final devices = ref.watch(devicesNotifierProvider).valueOrNull;
    final actuators = [
      for (final d in devices ?? const <Device>[])
        if (d.type.isActuator) d,
    ];
    final sensors = [
      for (final d in devices ?? const <Device>[])
        if (d.type.isSensor) d,
    ];
    final device = _find(actuators, _deviceId);
    final sensor = _find(sensors, _sensorId);
    final canSubmit =
        !_submitting &&
        _nameController.text.trim().isNotEmpty &&
        device != null &&
        (_triggerKind == _TriggerKind.time || sensor != null);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            const _DragHandle(),
            const SizedBox(height: 16),
            const _SheetTitle(),
            const Divider(height: 32),
            SafeTextField(
              label: 'Nom de l\'automatisation',
              hintText: 'Fermeture du soir',
              prefixIcon: Icons.edit_note,
              controller: _nameController,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(
                  CreateRoutineUseCase.maxNameLength,
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (devices == null)
              const Padding(
                padding: EdgeInsets.all(32),
                child: AppLoader(message: 'Chargement des équipements…'),
              )
            else ...[
              _StepCard(
                step: 1,
                title: 'QUAND (Déclencheur)',
                badge: 'Condition initiale',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _TriggerOption(
                          icon: Icons.schedule,
                          title: 'Une heure précise',
                          subtitle: 'Horaire / Routine',
                          selected: _triggerKind == _TriggerKind.time,
                          onTap: () =>
                              setState(() => _triggerKind = _TriggerKind.time),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TriggerOption(
                          icon: Icons.sensors,
                          title: 'Un capteur',
                          subtitle: 'Mouvement, fumée…',
                          selected: _triggerKind == _TriggerKind.sensor,
                          onTap: () => setState(
                            () => _triggerKind = _TriggerKind.sensor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_triggerKind == _TriggerKind.time)
                    _TimeSummary(time: _time, onEdit: _pickTime)
                  else
                    _DevicePicker(
                      label: 'Capteur déclencheur',
                      devices: sensors,
                      selectedId: sensor?.id,
                      onChanged: (id) => setState(() => _sensorId = id),
                    ),
                ],
              ),
              const _ThenDivider(),
              _StepCard(
                step: 2,
                title: 'ALORS (Action)',
                badge: 'Équipement cible',
                children: [
                  _DevicePicker(
                    label: 'Appareil sélectionné',
                    devices: actuators,
                    selectedId: device?.id,
                    onChanged: (id) => setState(() {
                      _deviceId = id;
                      _optionIndex = 0;
                    }),
                  ),
                  if (device != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Action à exécuter',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.onBackground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ActionChoices(
                      options: RoutineActionCatalog.optionsFor(device),
                      selectedIndex: _optionIndex,
                      onSelected: (index) =>
                          setState(() => _optionIndex = index),
                    ),
                  ],
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: AppTextStyles.bodyMd.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: 24),
              PrimaryActionButton(
                label: 'Enregistrer la routine',
                icon: Icons.check,
                isLoading: _submitting,
                onPressed: canSubmit ? () => _submit(device, sensor) : null,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Device? _find(List<Device> devices, int? id) {
    for (final device in devices) {
      if (device.id == id) return device;
    }
    return null;
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFFCBD5E1),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Créer une routine',
                style: AppTextStyles.headlineLg.copyWith(
                  fontSize: 26,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Définissez un déclencheur et une action automatisée',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Fermer',
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.title,
    required this.badge,
    required this.children,
  });

  final int step;
  final String title;
  final String badge;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceContainerHigh, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primaryContainer,
                child: Text(
                  '$step',
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.labelLg.copyWith(
                    fontSize: 16,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _TriggerOption extends StatelessWidget {
  const _TriggerOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.primaryContainer
        : AppColors.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? AppColors.surfaceContainerLow
            : AppColors.surfaceLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected
                ? AppColors.primaryContainer
                : AppColors.outlineVariant.withValues(alpha: 0.5),
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.labelLg.copyWith(
                          color: selected
                              ? AppColors.primary
                              : AppColors.onBackground,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeSummary extends StatelessWidget {
  const _TimeSummary({required this.time, required this.onEdit});

  final TimeOfDay time;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const IconTile(
            icon: Icons.alarm,
            background: AppColors.surfaceContainerHigh,
            size: 50,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormatter.time(
                    DateTime(2000, 1, 1, time.hour, time.minute),
                  ),
                  style: AppTextStyles.numericalDisplay.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                Text.rich(
                  const TextSpan(
                    text: 'Récurrence : ',
                    children: [
                      TextSpan(
                        text: 'Tous les jours',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(onPressed: onEdit, child: const Text('Modifier')),
        ],
      ),
    );
  }
}

class _DevicePicker extends StatelessWidget {
  const _DevicePicker({
    required this.label,
    required this.devices,
    required this.selectedId,
    required this.onChanged,
  });

  final String label;
  final List<Device> devices;
  final int? selectedId;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (devices.isEmpty) {
      return Text(
        'Aucun équipement disponible.',
        style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.onBackground),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          initialValue: selectedId,
          isExpanded: true,
          hint: const Text('Choisir…'),
          borderRadius: BorderRadius.circular(14),
          items: [
            for (final device in devices)
              DropdownMenuItem(
                value: device.id,
                child: Row(
                  children: [
                    Icon(
                      device.icon,
                      size: 20,
                      color: AppColors.primaryContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${device.name} • ${device.zone.label}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _ActionChoices extends StatelessWidget {
  const _ActionChoices({
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<RoutineActionOption> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < options.length; i++)
          ChoiceChip(
            label: Text(options[i].verb),
            selected: i == selectedIndex,
            showCheckmark: false,
            selectedColor: AppColors.primaryContainer,
            labelStyle: AppTextStyles.labelLg.copyWith(
              color: i == selectedIndex
                  ? AppColors.onPrimary
                  : AppColors.onBackground,
            ),
            onSelected: (_) => onSelected(i),
          ),
      ],
    );
  }
}

class _ThenDivider extends StatelessWidget {
  const _ThenDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          const Expanded(child: Divider()),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.arrow_downward,
                  size: 14,
                  color: AppColors.onPrimary,
                ),
                const SizedBox(width: 4),
                Text(
                  'ALORS',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

 import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/intervencio_detail.dart';
import '../../providers/intervention_provider.dart';
import '../../providers/api_providers.dart';
import '../../ui/widgets/intervention_dialogs.dart';
import '../../utils/edat_format.dart';

class InterventionScreen extends ConsumerStatefulWidget {
  final IntervencioDetailDto intervention;
  final int? edat;

  const InterventionScreen({
    Key? key,
    required this.intervention,
    this.edat,
  }) : super(key: key);

  @override
  ConsumerState<InterventionScreen> createState() => _InterventionScreenState();
}

class _InterventionScreenState extends ConsumerState<InterventionScreen> {
  int _lastPendingActionsSecond = -1;
  int _lastNextCycleSecond = -1;
  int _lastRhythmDialogSecond = -1;
  int _lastCycle = 1;
  Duration _lastCycleTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    final notifier = ref.read(interventionProvider(widget.intervention).notifier);
    notifier.onFinish = () {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/detall', arguments: widget.intervention.intervencioId);
      });
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(interventionProvider(widget.intervention));
    final notifier = ref.read(interventionProvider(widget.intervention).notifier);

    if (state.cicleActual != _lastCycle || state.tempsCicle < _lastCycleTime) {
      _lastPendingActionsSecond = -1;
      _lastNextCycleSecond = -1;
      _lastRhythmDialogSecond = -1;
      _lastCycle = state.cicleActual;
    }
    _lastCycleTime = state.tempsCicle;

    if (state.tempsCicle.inSeconds == 90 && _lastPendingActionsSecond != 90) {
      _lastPendingActionsSecond = 90;
      final requiredActions = notifier.getRequiredActionsForCycle();
      final pendingActions = <String>[];
      if (requiredActions.contains('adrenalina') && !state.adrenalinaAplicada) {
        pendingActions.add('Adrenalina');
      }
      if (requiredActions.contains('amiodarona') && !state.amiodaronaAplicada) {
        pendingActions.add('Amiodarona');
      }
      if (requiredActions.contains('descarrega') && !state.descarregaAplicada) {
        pendingActions.add('Descàrrega');
      }
      if (pendingActions.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          InterventionDialogs.showPendingActionsDialog(context, pendingActions);
        });
      }
    }

    if (state.tempsCicle.inSeconds == 110 && _lastNextCycleSecond != 110) {
      _lastNextCycleSecond = 110;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          final nextCycleActions = await notifier.getNextCycleActions();
          InterventionDialogs.showNextCycleWarning(context, nextCycleActions);
        } catch (e) {
          InterventionDialogs.showNextCycleWarning(context, ['Falten 10 segons per al següent cicle']);
        }
      });
    }

    if (state.tempsCicle.inSeconds == 119 && _lastRhythmDialogSecond != 119) {
      _lastRhythmDialogSecond = 119;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showRhythmChangeDialog(notifier);
      });
    }

    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('INTERVENCIÓ'),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPatientInfoAndTimers(state),
                const SizedBox(height: 24),
                _buildMedicalReminder(state),
                _buildCycleDrugs(state),
                if (state.tempsCicle.inSeconds >= 110 && state.tempsCicle.inSeconds < 120)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: _buildCycleDrugs(state, nextCycle: true),
                  ),
                const SizedBox(height: 24),
                _buildActionButtons(state),
                const SizedBox(height: 24),
                _buildReversibleCauses(state),
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      await notifier.finishIntervention();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'FINALITZAR INTERVENCIÓ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientInfoAndTimers(InterventionState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8EAEA),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ID Pacient: ${state.intervention.intervencioId}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Edat: ${EdatFormat.formatEdat(edat: state.intervention.edat, mesos: state.intervention.mesos)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pes: ${state.intervention.pes != null ? '${state.intervention.pes!.round()} kg' : '-'}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Temperatura: ${state.intervention.temperatura != null ? '${state.intervention.temperatura!.round()}°C' : '-'}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ritme: ${state.esDesfibrilable ? 'Desfibril·lable' : 'No desfibril·lable'}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              state.tempsTotal.inMinutes.toString().padLeft(2, '0'),
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            const Text(' : ', style: TextStyle(fontSize: 24)),
                            Text(
                              (state.tempsTotal.inSeconds % 60).toString().padLeft(2, '0'),
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${state.tempsCicle.inMinutes.toString().padLeft(2, '0')}:${(state.tempsCicle.inSeconds % 60).toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Cicle: ${state.cicleActual}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        } else {
          return Row(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8EAEA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ID Pacient: ${state.intervention.intervencioId}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Edat: ${EdatFormat.formatEdat(edat: state.intervention.edat, mesos: state.intervention.mesos)}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pes: ${state.intervention.pes != null ? '${state.intervention.pes!.round()} kg' : '-'}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Temperatura: ${state.intervention.temperatura != null ? '${state.intervention.temperatura!.round()}°C' : '-'}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ritme: ${state.esDesfibrilable ? 'Desfibril·lable' : 'No desfibril·lable'}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                state.tempsTotal.inMinutes.toString().padLeft(2, '0'),
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                              ),
                              const Text(' : ', style: TextStyle(fontSize: 28)),
                              Text(
                                (state.tempsTotal.inSeconds % 60).toString().padLeft(2, '0'),
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${state.tempsCicle.inMinutes.toString().padLeft(2, '0')}:${(state.tempsCicle.inSeconds % 60).toString().padLeft(2, '0')}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Cicle: ${state.cicleActual}',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildMedicalReminder(InterventionState state) {
    if (state.recordatoriMedic != null)
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          border: Border.all(color: Colors.orange),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.recordatoriMedic!,
                style: TextStyle(color: Colors.orange[800]),
              ),
            ),
            IconButton(
              icon: Icon(Icons.close, color: Colors.orange),
              onPressed: () => ref.read(interventionProvider(widget.intervention).notifier).clearMedicalReminder(),
            ),
          ],
        ),
      );
    return const SizedBox.shrink();
  }

  Widget _buildCycleDrugs(InterventionState state, {bool nextCycle = false}) {
    final requiredActions = ref.read(interventionProvider(widget.intervention).notifier).getRequiredActionsForCycle();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: nextCycle ? Colors.blue[50] : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: nextCycle ? Border.all(color: Colors.blue, width: 2) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nextCycle ? 'Següent cicle' : 'Cicle ${state.cicleActual}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: nextCycle ? Colors.blue[700] : null,
            ),
          ),
          const SizedBox(height: 8),
          if (state.pasActual != null && requiredActions.isNotEmpty) ...[
            if (requiredActions.contains('descarrega'))
              _buildDrugInfo(
                'Descàrrega',
                '${state.pasActual!.descarrega?.toStringAsFixed(0) ?? '-'} J',
                state.descarregaAplicada,
                nextCycle,
              ),
            if (requiredActions.contains('adrenalina'))
              _buildDrugInfo(
                'Adrenalina',
                '${state.pasActual!.dosisCalculades?['Adrenalina']?.toStringAsFixed(1) ?? '-'} ml de dilució 1:10.000',
                state.adrenalinaAplicada,
                nextCycle,
              ),
            if (requiredActions.contains('amiodarona'))
              _buildDrugInfo(
                'Amiodarona',
                '${state.pasActual!.dosisCalculades?['Amiodarona']?.round() ?? '-'} mg',
                state.amiodaronaAplicada,
                nextCycle,
              ),
          ] else ...[
            Text(
              'Continuar amb compressions',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDrugInfo(String name, String dose, bool applied, bool nextCycle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            applied ? Icons.check_circle : Icons.radio_button_unchecked,
            color: applied ? Colors.green : (nextCycle ? Colors.blue : Colors.grey),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$name: $dose',
              style: TextStyle(
                fontSize: 14,
                color: nextCycle ? Colors.blue[700] : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(InterventionState state) {
    final notifier = ref.read(interventionProvider(widget.intervention).notifier);
    final requiredActions = notifier.getRequiredActionsForCycle();

    return Column(
      children: [
        if (requiredActions.contains('descarrega'))
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: state.descarregaAplicada ? null : () => notifier.applyShock(),
              style: ElevatedButton.styleFrom(
                backgroundColor: state.descarregaAplicada ? Colors.green : Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(state.descarregaAplicada ? 'Descàrrega administrada' : 'Administrar Descàrrega'),
            ),
          ),
        if (requiredActions.contains('descarrega') &&
            (requiredActions.contains('adrenalina') || requiredActions.contains('amiodarona')))
          const SizedBox(height: 12),
        if (requiredActions.contains('adrenalina'))
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: state.adrenalinaAplicada ? null : () => notifier.applyAdrenalina(),
              style: ElevatedButton.styleFrom(
                backgroundColor: state.adrenalinaAplicada ? Colors.green : Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(state.adrenalinaAplicada ? 'Adrenalina administrada' : 'Administrar Adrenalina'),
            ),
          ),
        if (requiredActions.contains('adrenalina') && requiredActions.contains('amiodarona'))
          const SizedBox(height: 12),
        if (requiredActions.contains('amiodarona'))
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: state.amiodaronaAplicada ? null : () => notifier.applyAmiodarona(),
              style: ElevatedButton.styleFrom(
                backgroundColor: state.amiodaronaAplicada ? Colors.green : Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(state.amiodaronaAplicada ? 'Amiodarona administrada' : 'Administrar Amiodarona'),
            ),
          ),
      ],
    );
  }

  Widget _buildReversibleCauses(InterventionState state) {
    if (state.causesDisponibles.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.orange),
                const SizedBox(width: 8),
                const Text(
                  'Causes reversibles',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'No hi ha causes reversibles configurades per aquest protocol.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.checklist, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                'Causes reversibles',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...state.causesDisponibles.map((causa) {
            final nomCausa = causa.nomCausa ?? '';
            if (nomCausa.isEmpty) return const SizedBox.shrink();
            
            final isDiscarded = state.causesComprovades.contains(nomCausa);
            
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Checkbox(
                    value: isDiscarded,
                    onChanged: (bool? value) {
                      ref.read(interventionProvider(widget.intervention).notifier).toggleCause(nomCausa);
                    },
                  ),
                  Expanded(
                    child: Text(
                      nomCausa,
                      style: TextStyle(
                        fontSize: 14,
                        decoration: isDiscarded ? TextDecoration.lineThrough : TextDecoration.none,
                        color: isDiscarded ? Colors.grey : Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showRhythmChangeDialog(InterventionNotifier notifier) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Canvi de ritme'),
        content: const Text(
          'Ha canviat el ritme del pacient?\n\nSi el ritme ha canviat a desfibril·lable, canviareu al protocol corresponent.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('No ha canviat'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              notifier.changeProtocol(1);
            },
            child: const Text('Sí, és desfibril·lable'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              notifier.changeProtocol(2);
            },
            child: const Text('Sí, és no desfibril·lable'),
          ),
        ],
      ),
    );
  }
}
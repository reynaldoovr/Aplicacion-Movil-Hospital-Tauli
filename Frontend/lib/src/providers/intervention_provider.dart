 import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/intervencio_detail.dart';
import '../models/tractament.dart';
import '../models/event_create.dart';
import '../models/pas_protocol.dart';
import '../models/tancar_intervencio.dart';
import '../models/registre_intervencio.dart';
import '../models/causa_intervencio.dart';
import '../services/api_service.dart';
import '../providers/api_providers.dart';
import 'package:flutter/material.dart';

class InterventionState {
  final IntervencioDetailDto intervention;
  final int cicleActual;
  final bool esDesfibrilable;
  final Duration tempsTotal;
  final Duration tempsCicle;
  final bool adrenalinaAplicada;
  final bool amiodaronaAplicada;
  final bool descarregaAplicada;
  final Set<String> causesSeleccionades;
  final List<CausaIntervencioDto> causesDisponibles;
  final PasProtocolDto? pasActual;
  final String? recordatoriMedic;

  InterventionState({
    required this.intervention,
    required this.cicleActual,
    required this.esDesfibrilable,
    required this.tempsTotal,
    required this.tempsCicle,
    required this.adrenalinaAplicada,
    required this.amiodaronaAplicada,
    required this.descarregaAplicada,
    Set<String>? causesSeleccionades,
    List<CausaIntervencioDto>? causesDisponibles,
    this.pasActual,
    this.recordatoriMedic,
  })  : causesSeleccionades = causesSeleccionades ?? {},
        causesDisponibles = causesDisponibles ?? [];

  InterventionState copyWith({
    IntervencioDetailDto? intervention,
    int? cicleActual,
    bool? esDesfibrilable,
    Duration? tempsTotal,
    Duration? tempsCicle,
    bool? adrenalinaAplicada,
    bool? amiodaronaAplicada,
    bool? descarregaAplicada,
    Set<String>? causesSeleccionades,
    List<CausaIntervencioDto>? causesDisponibles,
    PasProtocolDto? pasActual,
    String? recordatoriMedic,
  }) {
    return InterventionState(
      intervention: intervention ?? this.intervention,
      cicleActual: cicleActual ?? this.cicleActual,
      esDesfibrilable: esDesfibrilable ?? this.esDesfibrilable,
      tempsTotal: tempsTotal ?? this.tempsTotal,
      tempsCicle: tempsCicle ?? this.tempsCicle,
      adrenalinaAplicada: adrenalinaAplicada ?? this.adrenalinaAplicada,
      amiodaronaAplicada: amiodaronaAplicada ?? this.amiodaronaAplicada,
      descarregaAplicada: descarregaAplicada ?? this.descarregaAplicada,
      causesSeleccionades: causesSeleccionades ?? this.causesSeleccionades,
      causesDisponibles: causesDisponibles ?? this.causesDisponibles,
      pasActual: pasActual ?? this.pasActual,
      recordatoriMedic: recordatoriMedic,
    );
  }

  Set<String> get causesComprovades => causesSeleccionades;
}

class InterventionNotifier extends StateNotifier<InterventionState> {
  final ApiService _apiService;
  Timer? _totalTimer;
  Timer? _cycleTimer;
  void Function()? onFinish;

  InterventionNotifier(this._apiService, IntervencioDetailDto intervention)
      : super(InterventionState(
          intervention: intervention,
          cicleActual: 1,
          esDesfibrilable: intervention.protocolId == 1,
          tempsTotal: Duration.zero,
          tempsCicle: Duration.zero,
          adrenalinaAplicada: false,
          amiodaronaAplicada: false,
          descarregaAplicada: false,
        )) {
    _loadCurrentStep();
    _loadAvailableCauses();
    _startTimers();
  }

  Future<void> _loadCurrentStep() async {
    try {
      final currentStep = await _apiService.getPasActual(state.intervention.intervencioId);
      state = state.copyWith(pasActual: currentStep);
    } catch (e) {
      
    }
  }

  Future<void> _loadAvailableCauses() async {
    try {
      final causes = await _apiService.fetchCausesIntervencio(state.intervention.intervencioId);
      causes.sort((a, b) => (a.nomCausa ?? '').compareTo(b.nomCausa ?? ''));
      
      final descartedCauseNames = causes
          .where((causa) => causa.estat == 'descartada')
          .map((causa) => causa.nomCausa ?? '')
          .where((nom) => nom.isNotEmpty)
          .toSet();

      state = state.copyWith(
        causesDisponibles: causes,
        causesSeleccionades: descartedCauseNames,
      );
    } catch (e) {
      
    }
  }

  void _startTimers() {
    _totalTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      state = state.copyWith(
        tempsTotal: state.tempsTotal + const Duration(seconds: 1),
      );
    });

    _cycleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final newCycleTime = state.tempsCicle + const Duration(seconds: 1);
      state = state.copyWith(tempsCicle: newCycleTime);

      if (newCycleTime.inSeconds >= 121) {
        nextCycle();
      }
    });
  }

  List<String> getRequiredActionsForCycle() {
    if (state.pasActual == null) return [];

    final actions = <String>[];

    if (state.pasActual!.descarregues != null &&
        state.pasActual!.descarregues!.isNotEmpty) {
      actions.add('descarrega');
    }

    if (state.pasActual!.farmacs != null) {
      if (state.pasActual!.farmacs!.contains('Adrenalina')) {
        actions.add('adrenalina');
      }
      if (state.pasActual!.farmacs!.contains('Amiodarona')) {
        actions.add('amiodarona');
      }
    }

    return actions;
  }

  double get dosisDescarrega => state.pasActual?.descarrega ?? 0.0;
  double get dosisAmiodarona => state.pasActual?.dosisCalculades?['Amiodarona'] ?? 0.0;
  double get dosisAdrenalina => state.pasActual?.dosisCalculades?['Adrenalina'] ?? 0.0;

  void _finishIntervention() {
    _totalTimer?.cancel();
    _cycleTimer?.cancel();
    if (onFinish != null) onFinish!();
  }

  Future<List<String>> getNextCycleActions() async {
    try {
      final nextStep = await _apiService.getSeguenPas(state.intervention.intervencioId);
      final nextCycleActions = <String>[];

      if (nextStep != null) {
        if (nextStep.descarregues != null && nextStep.descarregues!.isNotEmpty) {
          nextCycleActions.add('Descàrrega: ${nextStep.descarrega?.toStringAsFixed(0) ?? '-'} J');
        }

        if (nextStep.farmacs != null &&
            nextStep.farmacs!.isNotEmpty &&
            nextStep.dosisCalculades != null &&
            nextStep.dosisCalculades!.isNotEmpty) {
          if (nextStep.farmacs!.contains('Adrenalina') &&
              nextStep.dosisCalculades!.containsKey('Adrenalina')) {
            final dosisAdrenalina = nextStep.dosisCalculades!['Adrenalina'];
            if (dosisAdrenalina != null && dosisAdrenalina > 0) {
              nextCycleActions.add('Adrenalina: ${dosisAdrenalina.toStringAsFixed(1)} ml 1:10.000');
            }
          }

          if (nextStep.farmacs!.contains('Amiodarona') &&
              nextStep.dosisCalculades!.containsKey('Amiodarona')) {
            final dosisAmiodarona = nextStep.dosisCalculades!['Amiodarona'];
            if (dosisAmiodarona != null && dosisAmiodarona > 0) {
              nextCycleActions.add('Amiodarona: ${dosisAmiodarona.toStringAsFixed(1)} mg');
            }
          }
        }
      }

      if (nextCycleActions.isEmpty) {
        nextCycleActions.add('Continuar amb compressions');
      }

      return nextCycleActions;
    } catch (e) {
      return ['Falten 10 segons per al següent cicle'];
    }
  }

  Future<void> changeProtocol(int newProtocolId) async {
    try {
      final updatedIntervention = await _apiService.canviarProtocol(state.intervention.intervencioId, newProtocolId);

      state = state.copyWith(
        intervention: updatedIntervention,
        esDesfibrilable: updatedIntervention.protocolId == 1, 
        cicleActual: 1, 
        tempsCicle: Duration.zero, 
        adrenalinaAplicada: false, 
        amiodaronaAplicada: false,
        descarregaAplicada: false,
      );

      await _loadCurrentStep();
      await _loadAvailableCauses();
    } catch (e) {
      
    }
  }

  Future<void> nextCycle() async {
    final nextCycle = state.cicleActual + 1;

    try {
      state = state.copyWith(
        cicleActual: nextCycle,
        tempsCicle: Duration.zero,
        adrenalinaAplicada: false,
        amiodaronaAplicada: false,
        descarregaAplicada: false,
      );

      await _loadCurrentStep();

      if (state.pasActual != null) {
        final hasActions = (state.pasActual!.farmacs != null &&
                state.pasActual!.farmacs!.isNotEmpty) ||
            (state.pasActual!.descarregues != null &&
                state.pasActual!.descarregues!.isNotEmpty);

        if (!hasActions) {
          final event = EventCreateDto(
            tipusEsdeveniment: 'AVANÇAR_CICLE',
            pasProtocolId: state.pasActual!.pasProtocolId,
            horaEsdeveniment: DateTime.now(),
            registre: 'Compressions',
            dosis: 0.0,
            medicament: 'SISTEMA',
          );

          await _apiService.registrarEvent(
            state.intervention.intervencioId,
            event.toJson(),
          );
        }
      }
    } catch (e) {
      
    }
  }

  Future<void> applyAdrenalina() async {
    if (state.adrenalinaAplicada) return;

    try {
      final event = EventCreateDto(
        tipusEsdeveniment: 'Adrenalina',
        pasProtocolId: state.pasActual?.pasProtocolId,
        horaEsdeveniment: DateTime.now(),
        registre: 'Adrenalina ${dosisAdrenalina.toStringAsFixed(1)} ml de dilució 1:10.000',
        dosis: dosisAdrenalina,
        medicament: 'Adrenalina',
      );

      await _apiService.registrarEvent(
        state.intervention.intervencioId,
        event.toJson(),
      );

      state = state.copyWith(adrenalinaAplicada: true);
    } catch (e) {
      
    }
  }

  Future<void> applyAmiodarona() async {
    if (state.amiodaronaAplicada) return;

    try {
      final event = EventCreateDto(
        tipusEsdeveniment: 'Amiodarona',
        pasProtocolId: state.pasActual?.pasProtocolId,
        horaEsdeveniment: DateTime.now(),
        registre: 'Amiodarona ${dosisAmiodarona.round()} mg',
        dosis: dosisAmiodarona,
        medicament: 'Amiodarona',
      );

      await _apiService.registrarEvent(
        state.intervention.intervencioId,
        event.toJson(),
      );

      state = state.copyWith(amiodaronaAplicada: true);
    } catch (e) {
      
    }
  }

  Future<void> applyShock() async {
    if (state.descarregaAplicada) return;

    try {
      final event = EventCreateDto(
        tipusEsdeveniment: 'Descarrega',
        pasProtocolId: state.pasActual?.pasProtocolId,
        horaEsdeveniment: DateTime.now(),
        registre: 'Descàrrega ${dosisDescarrega.toStringAsFixed(0)} J',
        dosis: dosisDescarrega,
        medicament: 'Desfibrilador',
      );

      await _apiService.registrarEvent(
        state.intervention.intervencioId,
        event.toJson(),
      );

      state = state.copyWith(descarregaAplicada: true);
    } catch (e) {
      
    }
  }

  void toggleCause(String cause) {
    final newCauses = Set<String>.from(state.causesSeleccionades);
    final wasDiscarded = newCauses.contains(cause); 

    if (wasDiscarded) {
      newCauses.remove(cause);
      _recuperarCausa(cause);
    } else {
      newCauses.add(cause);
      _descartarCausa(cause);
    }

    state = state.copyWith(causesSeleccionades: newCauses);
  }

  Future<void> _descartarCausa(String nomCausa) async {
    try {
      await _apiService.descartarCausa(
        state.intervention.intervencioId,
        nomCausa,
      );
    } catch (e) {
      _loadAvailableCauses();
    }
  }

  Future<void> _recuperarCausa(String nomCausa) async {
    try {
      await _apiService.recuperarCausa(
        state.intervention.intervencioId,
        nomCausa,
      );
    } catch (e) {
      _loadAvailableCauses();
    }
  }

  void clearMedicalReminder() {
    state = state.copyWith(recordatoriMedic: null);
  }

  Future<void> finishIntervention() async {
    try {
      final tancarData = TancarIntervencioDto(
        participants: [],
        observacions: 'Intervenció finalitzada des de l\'aplicació',
        ritmeFinal: state.esDesfibrilable ? 'Desfibril·lable' : 'No desfibril·lable', 
      );

      await _apiService.closeIntervencio(
        state.intervention.intervencioId,
        tancarData.toJson(),
      );

      _finishIntervention();
    } catch (e) {
      _finishIntervention();
    }
  }

  @override
  void dispose() {
    _totalTimer?.cancel();
    _cycleTimer?.cancel();
    super.dispose();
  }
}

final interventionProvider = StateNotifierProvider.family<InterventionNotifier, InterventionState, IntervencioDetailDto>(
  (ref, intervention) => InterventionNotifier(ref.watch(apiServiceProvider), intervention),
);
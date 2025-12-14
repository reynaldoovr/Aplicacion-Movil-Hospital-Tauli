 import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitoritzacio_urgencies/src/services/api_service.dart';
import '../config/app_config.dart';

import '../models/pacient.dart';
import '../models/protocol.dart';
import '../models/intervencio_resum.dart';
import '../models/intervencio_detail.dart';
import '../models/intervencio_create.dart';
import '../models/tancar_intervencio.dart';
import '../models/tractament.dart';
import '../models/pas_protocol.dart';
import '../models/event_create.dart';
import '../models/registre_intervencio.dart';

final apiServiceProvider = Provider((_) => ApiService(baseUrl: AppConfig.baseUrl));

final protocolListProvider = FutureProvider<List<Protocol>>(
    (ref) => ref.watch(apiServiceProvider).fetchProtocols());

final intervListProvider = FutureProvider<List<IntervencioResumDto>>(
    (ref) => ref.watch(apiServiceProvider).fetchIntervencions());

final intervDetailProvider = FutureProvider.family<IntervencioDetailDto, int>(
    (ref, id) => ref.watch(apiServiceProvider).fetchIntervencioDetail(id));

final pasActualProvider = FutureProvider.family<PasProtocolDto?, int>(
    (ref, id) => ref.watch(apiServiceProvider).getPasActual(id));

final createIntervencioProvider = FutureProvider.family<IntervencioDetailDto, IntervencioCreateDto>(
    (ref, intervencio) => ref.watch(apiServiceProvider).createIntervencio(intervencio.toJson()));

final createEventProvider = FutureProvider.family<void, ({int id, EventCreateDto event})>(
    (ref, params) => ref.watch(apiServiceProvider).registrarEvent(params.id, params.event.toJson()));

final closeIntervencioProvider = FutureProvider.family<RegistreIntervencioDto, ({int id, TancarIntervencioDto data})>(
    (ref, params) => ref.watch(apiServiceProvider).closeIntervencio(params.id, params.data.toJson()));

final protocolStepsProvider = FutureProvider.family<List<PasProtocolDto>, int>(
    (ref, protocolId) => ref.watch(apiServiceProvider).fetchProtocolSteps(protocolId));
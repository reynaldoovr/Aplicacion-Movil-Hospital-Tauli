import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/intervencio_detail.dart';
import '../../models/intervencio_detail.dart';
import '../../providers/api_providers.dart';
import '../../providers/api_providers.dart';
import '../../utils/edat_format.dart';
import '../../services/api_service.dart';
import '../../services/api_service.dart';

class ConsultarIntervencioScreen extends ConsumerWidget {
  const ConsultarIntervencioScreen({Key? key}) : super(key: key);
  static const routeName = '/consultarIntervencio';

  String _formatDateTime(DateTime dateTime) {
    final hora = dateTime.hour.toString().padLeft(2, '0');
    final minuts = dateTime.minute.toString().padLeft(2, '0');
    final segons = dateTime.second.toString().padLeft(2, '0');
    return '$hora:$minuts:$segons';
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title, 
          style: const TextStyle(
            fontWeight: FontWeight.w600, 
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8EAEA),
            borderRadius: BorderRadius.circular(16),
          ),
          child: content,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idIntervencio = ModalRoute.of(context)!.settings.arguments as int;
    final detallAsync = ref.watch(intervDetailProvider(idIntervencio));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('ID PACIENT: $idIntervencio', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Image.asset(
            'img/menu_tauli.png',
            height: 28,
            width: 28,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: Container(
          color: const Color(0xFFFFF7FA),
          child: detallAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'Error en carregar les dades',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.toString(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.red),
                  ),
                ],
              ),
            ),
            data: (detall) => SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CONSULTAR INTERVENCIÓ',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  
                  _buildSection(
                    "Informació del pacient",
                    Column(
                      children: [
                        _buildInfoRow(
                          'Nom i cognoms', 
                          (detall.pacientNom?.isNotEmpty == true && detall.pacientCognoms?.isNotEmpty == true) 
                            ? '${detall.pacientNom}, ${detall.pacientCognoms}' 
                            : 'Pacient sense identificar'
                        ),
                        _buildInfoRow('Edat', EdatFormat.formatEdat(edat: detall.edat, mesos: detall.mesos)),
                        _buildInfoRow('Pes', detall.pes != null ? '${detall.pes!.round()} kg' : '-'),
                        if (detall.temperatura != null)
                          _buildInfoRow('Temperatura', '${detall.temperatura!.round()}°C'),
                      ],
                    ),
                  ),

                  
                  _buildSection(
                    "Equip mèdic",
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _getParticipants(idIntervencio),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        
                        if (snapshot.hasError) {
                          return const Text(
                            'Error carregant equip mèdic',
                            style: TextStyle(color: Colors.red),
                          );
                        }
                        
                        final participants = snapshot.data ?? [];
                        
                        if (participants.isEmpty) {
                          return const Text(
                            'No hi ha equip mèdic registrat',
                            style: TextStyle(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: Colors.grey,
                            ),
                          );
                        }
                        
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: participants.map((participant) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsets.only(right: 12),
                                    decoration: const BoxDecoration(
                                      color: Colors.blue,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '${participant['nom']} ${participant['cognoms']} (${participant['rol']})',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),

                  _buildSection(
                    "Notes de l'intervenció",
                    detall.notesFinals?.isNotEmpty == true
                      ? Text(
                          detall.notesFinals!,
                          style: const TextStyle(fontSize: 14),
                        )
                      : const Text(
                          'No hi ha notes registrades en aquesta intervenció',
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                  ),

                  _buildSection(
                    "Informació breu de l'intervenció",
                    Column(
                      children: [
                        _buildInfoRow('Ritme inicial', detall.ritmeInicial),
                        _buildInfoRow('Ritme final', detall.ritmeFinal?.isNotEmpty == true ? detall.ritmeFinal! : detall.ritmeInicial),
                        _buildInfoRow('Hora d\'inici', _formatDateTime(detall.dataHoraInici)),
                        _buildInfoRow('Hora de finalització', detall.dataHoraFi != null ? _formatDateTime(detall.dataHoraFi!) : 'En curs'),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            icon: const Text('INFORMACIÓ COMPLETA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            label: const Icon(Icons.info_outline, color: Colors.white),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2A5BFF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/detallComplet',
                                arguments: detall.intervencioId,
                              );
                            },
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
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _getParticipants(int idIntervencio) async {
    try {
      final apiService = ApiService();
      return await apiService.fetchParticipantsDetall(idIntervencio);
    } catch (e) {
      return [];
    }
  }
} 
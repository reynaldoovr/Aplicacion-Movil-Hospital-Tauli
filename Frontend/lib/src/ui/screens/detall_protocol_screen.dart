import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/protocol.dart';
import '../../models/pas_protocol.dart';
import '../../providers/api_providers.dart';

class DetallProtocolScreen extends ConsumerWidget {
  const DetallProtocolScreen({Key? key}) : super(key: key);
  static const routeName = '/detallProtocol';

  Widget _buildInfoRow(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              etiqueta,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(valor, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String titol, Widget contingut) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titol,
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
          child: contingut,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildStepItem(PasProtocolDto pas) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF2A5BFF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'CICLE ${pas.numeroCicle}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 50), 
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (pas.descarregues != null && pas.descarregues!.isNotEmpty) ...[
                  _buildStepDetailRow('Descàrregues', pas.descarregues!),
                ],
                if (pas.farmacs != null && pas.farmacs!.isNotEmpty) ...[
                  _buildStepDetailRow('Fàrmacs', pas.farmacs!),
                ],
                if (pas.dosis != null && pas.dosis!.isNotEmpty) ...[
                  _buildStepDetailRow('Dosis', pas.dosis!),
                ],
                
                if ((pas.descarregues == null || pas.descarregues!.isEmpty) &&
                    (pas.farmacs == null || pas.farmacs!.isEmpty) &&
                    (pas.dosis == null || pas.dosis!.isEmpty)) ...[
                  _buildStepDetailRow('Acció', 'Cicle de pausa - continuar amb compresions'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepDetailRow(String etiqueta, String contingut) {
    String contingutProcessat = contingut.replaceAll('\\n', '\n');
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$etiqueta:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              contingutProcessat,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final protocolData = ModalRoute.of(context)!.settings.arguments as Protocol;
    final pasosAsync = ref.watch(protocolStepsProvider(protocolData.protocolId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'PROTOCOL: ${protocolData.nom}',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DETALLS DEL PROTOCOL',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                _buildSection(
                  "Informació general",
                  Column(
                    children: [
                      _buildInfoRow('Nom', protocolData.nom),
                      _buildInfoRow('Codi', protocolData.protocolId.toString()),
                      _buildInfoRow('Interval per cicles', '${protocolData.intervalMinuts} minuts'),
                      if (protocolData.descripcio.isNotEmpty)
                        _buildInfoRow('Descripció', protocolData.descripcio),
                    ],
                  ),
                ),

                _buildSection(
                  "Pasos a seguir",
                  pasosAsync.when(
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (e, _) => Container(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            'Error carregant els pasos del protocol',
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            e.toString(),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    data: (pasos) {
                      if (pasos.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'Aquest protocol no té pasos definits',
                              style: TextStyle(
                                fontSize: 16,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: [
                          ...pasos.map((pas) => _buildStepItem(pas)),
                        ],
                      );
                    },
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
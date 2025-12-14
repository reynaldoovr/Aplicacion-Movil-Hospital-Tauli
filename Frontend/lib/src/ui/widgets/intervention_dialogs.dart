import 'package:flutter/material.dart';

class InterventionDialogs {
  static void showPendingActionsDialog(BuildContext context, List<String> pendingActions) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Accions pendents'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Falten 30 segons per finalitzar el cicle. Has d\'aplicar:'),
            const SizedBox(height: 16),
            ...pendingActions.map((action) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text('• $action', style: const TextStyle(fontWeight: FontWeight.bold)),
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entès'),
          ),
        ],
      ),
    );
  }

  static void showNextCycleWarning(BuildContext context, List<String> nextCycleActions) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Pròxim cicle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Falten 10 segons per iniciar el següent cicle.'),
            const SizedBox(height: 16),
            const Text('Preparar per aplicar:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...nextCycleActions.map((action) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text('• $action', style: const TextStyle(fontSize: 14)),
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entès'),
          ),
        ],
      ),
    );
  }

  static Future<bool> showRhythmChangeDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Comprovació del Ritme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'S\'ha completat el cicle de 2 minuts.\n\nSegueix en el mateix ritme?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'SÍ\n(Mateix ritme)',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'NO\n(Ha canviat)',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ) ?? false;
  }
} 
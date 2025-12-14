class EdatFormat {
  
  static String formatEdat({int? edat, int? mesos}) {
    if (edat != null && edat > 0) {
      return '$edat ${edat == 1 ? 'any' : 'anys'}';
    } else if (edat == 0 && mesos != null && mesos > 0) {
      return '$mesos ${mesos == 1 ? 'mes' : 'mesos'}';
    } else {
      return 'No especificat';
    }
  }
} 
class InteractionService {
  static final Map<String, List<String>> _interactions = {
    'warfarin': ['aspirin', 'ibuprofen', 'naproxen', 'vitamin e', 'ginkgo'],
    'aspirin': ['warfarin', 'ibuprofen', 'naproxen', 'heparin', 'clopidogrel'],
    'metformin': ['alcohol', 'contrast dye', 'furosemide'],
    'lisinopril': ['potassium', 'spironolactone', 'ibuprofen', 'naproxen'],
    'simvastatin': ['grapefruit', 'erythromycin', 'clarithromycin', 'niacin', 'gemfibrozil'],
    'atorvastatin': ['grapefruit', 'erythromycin', 'clarithromycin', 'niacin'],
    'amlodipine': ['simvastatin', 'cyclosporine'],
    'omeprazole': ['clopidogrel', 'methotrexate', 'iron'],
    'levothyroxine': ['calcium', 'iron', 'antacids', 'omeprazole'],
    'amoxicillin': ['warfarin', 'methotrexate'],
    'ibuprofen': ['aspirin', 'warfarin', 'lisinopril', 'lithium', 'methotrexate'],
    'metoprolol': ['verapamil', 'diltiazem', 'clonidine', 'insulin'],
    'insulin': ['metoprolol', 'alcohol', 'thiazolidinediones'],
    'clopidogrel': ['omeprazole', 'aspirin'],
    'prednisone': ['ibuprofen', 'aspirin', 'warfarin', 'insulin', 'metformin'],
  };

  List<Map<String, String>> checkInteractions(List<String> medicationNames) {
    final results = <Map<String, String>>[];
    final lower = medicationNames.map((n) => n.toLowerCase().trim()).toList();

    for (int i = 0; i < lower.length; i++) {
      for (int j = i + 1; j < lower.length; j++) {
        final interactions = _interactions[lower[i]];
        if (interactions != null && interactions.contains(lower[j])) {
          results.add({'drug1': medicationNames[i], 'drug2': medicationNames[j],
            'warning': '${medicationNames[i]} may interact with ${medicationNames[j]}. Consult your doctor.'});
        }
        final reverse = _interactions[lower[j]];
        if (reverse != null && reverse.contains(lower[i]) &&
            !results.any((r) => r['drug1'] == medicationNames[j] && r['drug2'] == medicationNames[i])) {
          results.add({'drug1': medicationNames[j], 'drug2': medicationNames[i],
            'warning': '${medicationNames[j]} may interact with ${medicationNames[i]}. Consult your doctor.'});
        }
      }
    }
    return results;
  }
}

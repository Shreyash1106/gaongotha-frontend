class TradeUnitHelper {
  TradeUnitHelper._();

  /// Determines the appropriate unit label (e.g. 'trees', 'goats', 'birds', 'cattle', 'units')
  /// based on trade category, title, and breed/variety.
  static String getTradeUnitLabel({
    String? category,
    String? title,
    String? breedOrVariety,
    String? unitFromModel,
  }) {
    final combined = '${category ?? ''} ${title ?? ''} ${breedOrVariety ?? ''}'.toLowerCase();

    // Specific category checks first
    if (combined.contains('mango') ||
        combined.contains('tree') ||
        combined.contains('tress') ||
        combined.contains('orchard')) {
      return 'trees';
    }
    if (combined.contains('fruit') || combined.contains('crop') || combined.contains('plant')) {
      return 'units';
    }
    if (combined.contains('goat') ||
        combined.contains('sheep') ||
        combined.contains('buck') ||
        combined.contains('doe') ||
        combined.contains('kid')) {
      return 'goats';
    }
    if (combined.contains('cattle') ||
        combined.contains('cow') ||
        combined.contains('buffalo') ||
        combined.contains('calf') ||
        combined.contains('dairy')) {
      return 'cattle';
    }
    if (combined.contains('poultry') ||
        combined.contains('broiler') ||
        combined.contains('bird') ||
        combined.contains('layer') ||
        combined.contains('chicken') ||
        combined.contains('egg')) {
      return 'birds';
    }
    if (combined.contains('fish') || combined.contains('fishery') || combined.contains('prawn')) {
      return 'fish';
    }

    // If unitFromModel is provided and is a specific valid unit, use it
    if (unitFromModel != null && unitFromModel.trim().isNotEmpty) {
      final u = unitFromModel.trim().toLowerCase();
      if (u != 'birds' && u != 'quintal' && u != 'standard' && u != 'unit' && u != 'units') {
        return unitFromModel.trim();
      }
    }

    return 'units';
  }

  /// Adapt specification keys based on category so that e.g. Mango trees don't show "Vaccination Plan"
  static String getSpecificationLabel(
    String originalKey, {
    String? category,
    String? title,
    String? breedOrVariety,
  }) {
    final combined = '${category ?? ''} ${title ?? ''} ${breedOrVariety ?? ''}'.toLowerCase();

    // Fruit / Crop / Trees
    if (combined.contains('mango') ||
        combined.contains('tree') ||
        combined.contains('tress') ||
        combined.contains('fruit') ||
        combined.contains('crop') ||
        combined.contains('orchard') ||
        combined.contains('plant') ||
        combined.contains('acre')) {
      if (originalKey == 'Breed / Variety') return 'Variety / Type';
      if (originalKey == 'Feed Type') return 'Nutrient & Fertilizer Plan';
      if (originalKey == 'Vaccination Plan') return 'Crop Protection & Spray Schedule';
      if (originalKey == 'Farm / Shed') return 'Farm / Orchard Location';
      return originalKey;
    }

    // Goats / Cattle / Livestock / Dairy
    if (combined.contains('goat') ||
        combined.contains('sheep') ||
        combined.contains('cattle') ||
        combined.contains('cow') ||
        combined.contains('buffalo') ||
        combined.contains('livestock') ||
        combined.contains('dairy')) {
      if (originalKey == 'Breed / Variety') return 'Breed / Variety';
      if (originalKey == 'Feed Type') return 'Fodder & Feed Type';
      if (originalKey == 'Vaccination Plan') return 'Vaccination & Health Plan';
      if (originalKey == 'Farm / Shed') return 'Farm / Shed Location';
      return originalKey;
    }

    // Poultry / Birds
    if (combined.contains('poultry') ||
        combined.contains('broiler') ||
        combined.contains('bird') ||
        combined.contains('chicken')) {
      return originalKey;
    }

    // Generic fallback
    if (originalKey == 'Breed / Variety') return 'Variety / Type';
    if (originalKey == 'Feed Type') return 'Nutrition / Feed Plan';
    if (originalKey == 'Vaccination Plan') return 'Health & Care Schedule';
    if (originalKey == 'Farm / Shed') return 'Location / Shed';
    return originalKey;
  }

  /// Determines appropriate deal milestones/statuses dynamically based on category/title
  static List<String> getDealMilestones({
    String? category,
    String? title,
    String? breedOrVariety,
  }) {
    final combined = '${category ?? ''} ${title ?? ''} ${breedOrVariety ?? ''}'.toLowerCase();

    // Fruit / Crop / Trees / Orchard
    if (combined.contains('mango') ||
        combined.contains('tree') ||
        combined.contains('tress') ||
        combined.contains('fruit') ||
        combined.contains('crop') ||
        combined.contains('orchard') ||
        combined.contains('plant') ||
        combined.contains('acre')) {
      return [
        'Signed',
        'Flowering & Care',
        'Fruit Growth phase',
        'Ready for harvest',
      ];
    }

    // Goats / Cattle / Livestock / Dairy
    if (combined.contains('goat') ||
        combined.contains('sheep') ||
        combined.contains('cattle') ||
        combined.contains('cow') ||
        combined.contains('buffalo') ||
        combined.contains('livestock') ||
        combined.contains('dairy')) {
      return [
        'Signed',
        'Stock Placed',
        'Growth phase',
        'Ready for sale',
      ];
    }

    // Poultry / Birds
    if (combined.contains('poultry') ||
        combined.contains('broiler') ||
        combined.contains('bird') ||
        combined.contains('chicken')) {
      return [
        'Signed',
        'Chicks placed',
        'Growth phase',
        'Ready for harvest',
      ];
    }

    // Generic fallback
    return [
      'Signed',
      'Batch Placed',
      'Growth tracking',
      'Ready for harvest',
    ];
  }

  /// Determines appropriate update hint text dynamically
  static String getUpdateHintText({
    String? category,
    String? title,
    String? breedOrVariety,
  }) {
    final combined = '${category ?? ''} ${title ?? ''} ${breedOrVariety ?? ''}'.toLowerCase();

    if (combined.contains('mango') ||
        combined.contains('tree') ||
        combined.contains('tress') ||
        combined.contains('fruit') ||
        combined.contains('crop') ||
        combined.contains('orchard') ||
        combined.contains('plant') ||
        combined.contains('acre')) {
      return 'Trees flowering healthy this week, irrigation and nutrient schedule on track...';
    }

    if (combined.contains('goat') ||
        combined.contains('sheep') ||
        combined.contains('cattle') ||
        combined.contains('cow') ||
        combined.contains('buffalo') ||
        combined.contains('livestock') ||
        combined.contains('dairy')) {
      return 'Stock weight gain stable, fodder intake and health schedule healthy...';
    }

    if (combined.contains('poultry') ||
        combined.contains('broiler') ||
        combined.contains('bird') ||
        combined.contains('chicken')) {
      return 'Birds crossed 1.4 kg average this week, feed conversion looking healthy...';
    }

    return 'Share current progress, health status, and growth metrics for this trade...';
  }
}


class FirstAidStep {
  final String imageAsset;
  final String labelTagalog;
  final String labelEnglish;

  const FirstAidStep({
    required this.imageAsset,
    required this.labelTagalog,
    required this.labelEnglish,
  });
}

/// Icon-first instructions — minimal text by design, since the target
/// users may be reading under panic or have limited literacy.
/// Source real medical content from DOH/RITM/WHO guidance before pilot use.
const List<FirstAidStep> firstAidSteps = [
  FirstAidStep(
    imageAsset: 'assets/images/firstaid/01_stay_calm.png',
    labelTagalog: 'Manatiling kalmado. Huwag tumakbo.',
    labelEnglish: 'Stay calm. Do not run.',
  ),
  FirstAidStep(
    imageAsset: 'assets/images/firstaid/02_immobilize.png',
    labelTagalog: 'Huwag igalaw ang nakagat na bahagi.',
    labelEnglish: 'Immobilize the bitten limb.',
  ),
  FirstAidStep(
    imageAsset: 'assets/images/firstaid/03_remove_items.png',
    labelTagalog: 'Alisin ang singsing, relo, o masikip na damit.',
    labelEnglish: 'Remove rings, watches, tight clothing near the bite.',
  ),
  FirstAidStep(
    imageAsset: 'assets/images/firstaid/04_no_tourniquet.png',
    labelTagalog: 'HUWAG gumamit ng tourniquet o gupitin ang sugat.',
    labelEnglish: 'DO NOT apply a tourniquet or cut the wound.',
  ),
  FirstAidStep(
    imageAsset: 'assets/images/firstaid/05_transport.png',
    labelTagalog: 'Dalhin agad sa pinakamalapit na ospital.',
    labelEnglish: 'Transport immediately to the nearest hospital.',
  ),
];

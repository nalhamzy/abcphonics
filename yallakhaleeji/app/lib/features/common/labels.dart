import 'package:material_ui/material_ui.dart';

import '../../domain/learner.dart';
import '../../l10n/app_localizations.dart';

extension JobLabel on Job {
  String label(AppLocalizations l10n) => switch (this) {
    Job.driver => l10n.jobDriver,
    Job.construction => l10n.jobConstruction,
    Job.domestic => l10n.jobDomestic,
    Job.shop => l10n.jobShop,
    Job.other => l10n.jobOther,
  };

  IconData get icon => switch (this) {
    Job.driver => Icons.local_taxi_rounded,
    Job.construction => Icons.construction_rounded,
    Job.domestic => Icons.home_rounded,
    Job.shop => Icons.storefront_rounded,
    Job.other => Icons.work_outline_rounded,
  };
}

extension CountryLabel on Country {
  String label(AppLocalizations l10n) => switch (this) {
    Country.om => l10n.countryOm,
    Country.sa => l10n.countrySa,
    Country.ae => l10n.countryAe,
    Country.kw => l10n.countryKw,
    Country.qa => l10n.countryQa,
    Country.bh => l10n.countryBh,
    Country.notYet => l10n.countryNotYet,
  };
}

/// Phrasebook category ids (SPEC F7), as stored in `phrases.category`.
String categoryLabel(AppLocalizations l10n, String category) =>
    switch (category) {
      'emergency' => l10n.categoryEmergency,
      'police' => l10n.categoryPolice,
      'hospital' => l10n.categoryHospital,
      'salary' => l10n.categorySalary,
      'housing' => l10n.categoryHousing,
      'transport' => l10n.categoryTransport,
      'phone' => l10n.categoryPhone,
      'numbers' => l10n.categoryNumbers,
      'shopping' => l10n.categoryShopping,
      'polite' => l10n.categoryPolite,
      _ => category,
    };

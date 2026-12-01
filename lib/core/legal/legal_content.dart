import '../constants/app_constants.dart';

class LegalSection {
  final String heading;
  final String body;
  const LegalSection(this.heading, this.body);
}

class LegalDocument {
  final String title;
  final String lastUpdated;
  final String intro;
  final List<LegalSection> sections;
  const LegalDocument({
    required this.title,
    required this.lastUpdated,
    required this.intro,
    required this.sections,
  });
}

/// Real, substantive French legal content. Placeholders in [brackets] must be
/// filled with the real legal entity's details before publishing.
abstract final class LegalContent {
  static const _lastUpdated = '1er janvier 2026';

  static const privacyPolicy = LegalDocument(
    title: 'Politique de confidentialité',
    lastUpdated: _lastUpdated,
    intro:
        'CyberFit accorde une importance particulière à la protection de vos '
        'données personnelles. La présente politique explique quelles données '
        'nous collectons, pourquoi, pendant combien de temps, et quels sont '
        'vos droits, conformément au Règlement Général sur la Protection des '
        'Données (RGPD) et à la loi Informatique et Libertés.',
    sections: [
      LegalSection(
        '1. Responsable du traitement',
        'Le responsable du traitement est ${AppConstants.companyName} '
            '(${AppConstants.companyLegalForm}), [adresse du siège social]. '
            'Pour toute question relative à vos données, vous pouvez contacter '
            'notre délégué à la protection des données (DPO) à l\'adresse '
            '${AppConstants.dpoEmail}.',
      ),
      LegalSection(
        '2. Données collectées',
        'Nous collectons :\n'
            '• Données de compte : adresse e-mail, nom affiché, et, si vous '
            'utilisez Google Sign-In, l\'identifiant Google associé.\n'
            '• Données d\'usage : score CyberFit et sa répartition par domaine, '
            'défis et quiz complétés, points, séries (streaks), badges, niveau, '
            'date de dernière activité.\n'
            '• Préférences : thème, paramètres de notification, guides favoris '
            '(stockés localement sur votre appareil).\n'
            '• Données techniques de notification : jeton d\'appareil pour '
            'l\'envoi de rappels.\n\n'
            'Les outils « Se protéger » (vérification de mot de passe, analyse '
            'd\'URL) s\'exécutent localement sur votre appareil : les valeurs '
            'que vous y saisissez ne sont jamais transmises à nos serveurs.',
      ),
      LegalSection(
        '3. Finalités et bases légales',
        '• Fournir le service (compte, progression, gamification) — exécution '
            'du contrat.\n'
            '• Vous envoyer des rappels et notifications — votre consentement, '
            'retirable à tout moment dans les réglages.\n'
            '• Mesure d\'audience et amélioration du produit — votre '
            'consentement (vous pouvez le refuser sans perdre l\'accès au '
            'service).\n'
            '• Sécurité et prévention de la fraude — intérêt légitime.',
      ),
      LegalSection(
        '4. Destinataires et sous-traitants',
        'Vos données sont hébergées chez '
            '${AppConstants.hostingProvider} et traitées par nos sous-traitants '
            'techniques (Firebase Authentication, Cloud Firestore, Firebase '
            'Cloud Messaging, Firebase Analytics). Les paiements d\'abonnement '
            'sont gérés par les plateformes Apple App Store, Google Play et/ou '
            'notre prestataire de paiement, qui ne nous transmettent pas vos '
            'données bancaires. Nous ne vendons jamais vos données.',
      ),
      LegalSection(
        '5. Transferts hors UE',
        'Certains sous-traitants peuvent traiter des données en dehors de '
            'l\'Union européenne. Dans ce cas, ces transferts sont encadrés par '
            'les clauses contractuelles types de la Commission européenne ou un '
            'mécanisme équivalent garantissant un niveau de protection adéquat.',
      ),
      LegalSection(
        '6. Durée de conservation',
        'Vos données de compte sont conservées tant que votre compte est '
            'actif. En cas d\'inactivité prolongée (3 ans), ou sur votre '
            'demande de suppression, elles sont effacées. Les données agrégées '
            'et anonymisées peuvent être conservées à des fins statistiques.',
      ),
      LegalSection(
        '7. Vos droits',
        'Vous disposez des droits d\'accès, de rectification, d\'effacement, de '
            'limitation, d\'opposition et de portabilité de vos données. '
            'Depuis l\'application, vous pouvez exporter vos données ou '
            'supprimer votre compte à tout moment (Réglages → Mes données). '
            'Vous pouvez aussi nous écrire à ${AppConstants.privacyEmail}. '
            'Vous avez le droit d\'introduire une réclamation auprès de la CNIL '
            '(www.cnil.fr).',
      ),
      LegalSection(
        '8. Sécurité',
        'Nous mettons en œuvre des mesures techniques et organisationnelles '
            'appropriées (chiffrement en transit, contrôle d\'accès, règles de '
            'sécurité Firestore) pour protéger vos données contre tout accès '
            'non autorisé, perte ou altération.',
      ),
      LegalSection(
        '9. Mineurs',
        'CyberFit ne s\'adresse pas aux personnes de moins de 15 ans. Nous ne '
            'collectons pas sciemment de données concernant des mineurs sans le '
            'consentement des titulaires de l\'autorité parentale.',
      ),
      LegalSection(
        '10. Modifications',
        'Cette politique peut évoluer. En cas de modification substantielle, '
            'nous vous en informerons et solliciterons à nouveau votre '
            'consentement lorsque la loi l\'exige.',
      ),
    ],
  );

  static const termsOfService = LegalDocument(
    title: 'Conditions Générales d\'Utilisation',
    lastUpdated: _lastUpdated,
    intro:
        'Les présentes conditions générales d\'utilisation (CGU) régissent '
        'l\'accès et l\'usage de l\'application CyberFit. En créant un compte, '
        'vous acceptez ces conditions sans réserve.',
    sections: [
      LegalSection(
        '1. Objet du service',
        'CyberFit est une application de sensibilisation et d\'hygiène '
            'numérique proposant des contenus pédagogiques, des outils '
            'd\'auto-évaluation et un suivi de progression. CyberFit fournit '
            'des recommandations à visée éducative ; il ne constitue ni un '
            'audit de sécurité, ni une certification, ni un conseil '
            'professionnel individualisé.',
      ),
      LegalSection(
        '2. Compte utilisateur',
        'Vous êtes responsable de l\'exactitude des informations fournies et '
            'de la confidentialité de vos identifiants. Vous vous engagez à ne '
            'pas usurper l\'identité d\'un tiers ni à partager votre compte.',
      ),
      LegalSection(
        '3. Offres et abonnements',
        'CyberFit propose une offre gratuite et des abonnements payants '
            '(Premium particulier, et offres Business pour les organisations). '
            'Les abonnements sont facturés via les plateformes applicatives ou '
            'notre prestataire de paiement, se renouvellent automatiquement et '
            'sont résiliables à tout moment. Aucun remboursement n\'est dû pour '
            'une période déjà entamée, sauf disposition légale contraire '
            '(droit de rétractation).',
      ),
      LegalSection(
        '4. Offres Business',
        'Dans le cadre des offres Business, l\'organisation souscriptrice est '
            'responsable de la gestion de ses membres et des sièges attribués. '
            'Les tableaux de bord mis à disposition des administrateurs ne '
            'présentent que des indicateurs agrégés et respectent la vie privée '
            'des membres.',
      ),
      LegalSection(
        '5. Propriété intellectuelle',
        'L\'ensemble des contenus (textes, défis, guides, visuels, code) est '
            'protégé par le droit de la propriété intellectuelle et reste la '
            'propriété de CyberFit. Toute reproduction non autorisée est '
            'interdite.',
      ),
      LegalSection(
        '6. Usage acceptable',
        'Vous vous engagez à ne pas détourner les outils de l\'application à '
            'des fins malveillantes, ni à tenter d\'en compromettre la sécurité '
            'ou la disponibilité.',
      ),
      LegalSection(
        '7. Responsabilité',
        'CyberFit s\'efforce d\'assurer l\'exactitude des contenus mais ne '
            'saurait garantir l\'absence totale d\'erreur. Le service est '
            'fourni « en l\'état ». CyberFit ne saurait être tenu responsable '
            'des conséquences d\'une décision prise sur la seule base des '
            'informations fournies par l\'application.',
      ),
      LegalSection(
        '8. Résiliation',
        'Vous pouvez supprimer votre compte à tout moment. Nous pouvons '
            'suspendre un compte en cas de violation des présentes CGU.',
      ),
      LegalSection(
        '9. Droit applicable',
        'Les présentes CGU sont soumises au droit français. Tout litige sera '
            'porté devant les tribunaux compétents, sous réserve des '
            'dispositions protectrices applicables aux consommateurs.',
      ),
    ],
  );

  static const legalNotice = LegalDocument(
    title: 'Mentions légales',
    lastUpdated: _lastUpdated,
    intro:
        'Conformément à la loi n° 2004-575 du 21 juin 2004 pour la confiance '
        'dans l\'économie numérique, voici les informations relatives à '
        'l\'éditeur de l\'application CyberFit.',
    sections: [
      LegalSection(
        'Éditeur',
        '${AppConstants.companyName} — ${AppConstants.companyLegalForm}\n'
            '[Adresse du siège social]\n'
            '[Capital social] — [RCS / SIREN]\n'
            'Contact : ${AppConstants.companyEmail}',
      ),
      LegalSection(
        'Directeur de la publication',
        '[Nom du représentant légal]',
      ),
      LegalSection(
        'Hébergement',
        'L\'application et ses données sont hébergées par '
            '${AppConstants.hostingProvider}.',
      ),
      LegalSection(
        'Délégué à la protection des données',
        'Pour toute question relative à vos données personnelles : '
            '${AppConstants.dpoEmail}.',
      ),
      LegalSection(
        'Médiation de la consommation',
        'Conformément au Code de la consommation, le consommateur peut '
            'recourir gratuitement à un médiateur de la consommation en vue de '
            'la résolution amiable d\'un litige. [Coordonnées du médiateur].',
      ),
    ],
  );
}

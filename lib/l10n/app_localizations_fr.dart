// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Forever One';

  @override
  String get appTagline =>
      'Le système d\'exploitation IA des petites entreprises';

  @override
  String get login => 'Connexion';

  @override
  String get loginSubtitle => 'Accédez à votre espace de gestion';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get logout => 'Déconnexion';

  @override
  String get copyright => 'ForeverSoftware © 2026';

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String welcome(String email) {
    return 'Bienvenue, $email';
  }

  @override
  String get revenue => 'CA HT';

  @override
  String get receivables => 'Créances';

  @override
  String get payables => 'Dettes';

  @override
  String get lowStockAlerts => 'Alertes stock';

  @override
  String get management => 'Gestion';

  @override
  String get aiCopilot => 'Copilote IA';

  @override
  String get insights => 'Analyses';

  @override
  String get generatePdfReport => 'Générer le rapport PDF';

  @override
  String get products => 'Produits';

  @override
  String get warehouses => 'Dépôts';

  @override
  String get movements => 'Mouvements de stock';

  @override
  String get customers => 'Clients';

  @override
  String get suppliers => 'Fournisseurs';

  @override
  String get sales => 'Ventes';

  @override
  String get purchases => 'Achats';

  @override
  String get scanner => 'Scanner';

  @override
  String get audit => 'Audit';

  @override
  String get name => 'Nom';

  @override
  String get phone => 'Téléphone';

  @override
  String get price => 'Prix';

  @override
  String get cost => 'Coût';

  @override
  String get minThreshold => 'Seuil min';

  @override
  String get unit => 'Unité';

  @override
  String get quantity => 'Quantité';

  @override
  String get qty => 'Qté';

  @override
  String get note => 'Note';

  @override
  String get noteOptional => 'Note (optionnel)';

  @override
  String get creditLimit => 'Plafond de crédit';

  @override
  String get leadTimeDays => 'Délai de livraison (jours)';

  @override
  String get location => 'Emplacement';

  @override
  String get date => 'Date';

  @override
  String get amount => 'Montant';

  @override
  String get total => 'Total';

  @override
  String get status => 'Statut';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get confirm => 'Confirmer';

  @override
  String get refresh => 'Actualiser';

  @override
  String get delete => 'Supprimer';

  @override
  String get newProduct => 'Nouveau produit';

  @override
  String get newCustomer => 'Nouveau client';

  @override
  String get newSupplier => 'Nouveau fournisseur';

  @override
  String get newSale => 'Nouvelle vente';

  @override
  String get newPurchase => 'Nouvel achat';

  @override
  String get product => 'Produit';

  @override
  String get customer => 'Client';

  @override
  String get supplier => 'Fournisseur';

  @override
  String get warehouse => 'Dépôt';

  @override
  String get threshold => 'Seuil';

  @override
  String get margin => 'marge';

  @override
  String get creditLimitShort => 'Plafond';

  @override
  String get noProducts => 'Aucun produit';

  @override
  String get noCustomers => 'Aucun client';

  @override
  String get noSuppliers => 'Aucun fournisseur';

  @override
  String get noSales => 'Aucune vente';

  @override
  String get noPurchases => 'Aucun achat';

  @override
  String get noWarehouses => 'Aucun dépôt';

  @override
  String get tapPlusToAdd => 'Appuyez sur + pour en ajouter un';

  @override
  String get tapPlusToCreate => 'Appuyez sur + pour en créer une';

  @override
  String get tapPlusToRecord => 'Appuyez sur + pour en enregistrer un';

  @override
  String get addProductLine => 'Ajouter un produit';

  @override
  String get noLines => 'Aucune ligne';

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '1 ligne',
    );
    return '$_temp0';
  }

  @override
  String get addAtLeastOneProduct => 'Ajoutez au moins un produit';

  @override
  String get unitCost => 'Coût unitaire';

  @override
  String get confirmSale => 'Confirmer la vente';

  @override
  String get confirmPurchase => 'Confirmer l\'achat';

  @override
  String saleCreated(String total) {
    return 'Vente créée · Total $total DT';
  }

  @override
  String purchaseRecorded(String total) {
    return 'Achat enregistré · Total $total DT';
  }

  @override
  String get confirmed => 'Confirmée';

  @override
  String get cancelled => 'Annulée';

  @override
  String get draft => 'Brouillon';

  @override
  String get received => 'Reçu';

  @override
  String get payment => 'Paiement';

  @override
  String get movementType => 'Type de mouvement';

  @override
  String get stockIn => 'Entrée';

  @override
  String get stockOut => 'Sortie';

  @override
  String get transfer => 'Transfert';

  @override
  String get correction => 'Correction';

  @override
  String get recordMovement => 'Enregistrer le mouvement';

  @override
  String get stockMovement => 'Mouvement de stock';

  @override
  String movementRecorded(int stock) {
    return 'Mouvement enregistré · Stock actuel : $stock';
  }

  @override
  String currentStockAfter(int stock) {
    return 'Stock actuel après mouvement : $stock';
  }

  @override
  String get paidInFull => 'Entièrement payé';

  @override
  String get balanceDue => 'Solde à régler';

  @override
  String get alreadyPaid => 'Déjà payé';

  @override
  String get remainingDue => 'Reste dû';

  @override
  String percentSettled(String percent) {
    return '$percent % réglé';
  }

  @override
  String get recordPayment => 'Enregistrer le paiement';

  @override
  String get payFullAmount => 'Régler la totalité';

  @override
  String get paymentMethod => 'Mode de paiement';

  @override
  String get cash => 'Espèces';

  @override
  String get bankTransfer => 'Virement';

  @override
  String get check => 'Chèque';

  @override
  String get recordThePayment => 'Enregistrer le paiement';

  @override
  String get scanDocument => 'Scanner un document';

  @override
  String get photographInvoice => 'Photographiez une facture';

  @override
  String get amountsExtractedAutomatically =>
      'Les montants seront extraits automatiquement';

  @override
  String get camera => 'Caméra';

  @override
  String get gallery => 'Galerie';

  @override
  String get analyzingDocument => 'Analyse du document en cours...';

  @override
  String get extractionReliable => 'Extraction fiable';

  @override
  String get verificationAdvised => 'Vérification conseillée';

  @override
  String get verificationRequired => 'Vérification nécessaire';

  @override
  String extractionConfidence(int confidence) {
    return 'Confiance de l\'extraction : $confidence %';
  }

  @override
  String get checkAndCorrect => 'Vérifiez et corrigez si nécessaire';

  @override
  String get validateAndSave => 'Valider et enregistrer';

  @override
  String get rawExtractedText => 'Texte brut extrait';

  @override
  String get noTextDetected => '(aucun texte détecté)';

  @override
  String get documentValidated => 'Document validé et enregistré';

  @override
  String get aiAssistant => 'Assistant métier';

  @override
  String get askYourBusiness => 'Interrogez votre entreprise';

  @override
  String get askQuestionSubtitle =>
      'Posez une question sur vos ventes, votre stock ou vos clients';

  @override
  String get askYourQuestion => 'Posez votre question...';

  @override
  String get analyzingData => 'Réflexion en cours…';

  @override
  String get suggestStockRupture => 'Quels produits risquent une rupture ?';

  @override
  String get suggestCustomerDebts => 'Quels clients me doivent de l\'argent ?';

  @override
  String get suggestActivitySummary => 'Fais-moi un résumé de mon activité';

  @override
  String get insightsAndForecasts => 'Analyses & prévisions';

  @override
  String get stock => 'Stock';

  @override
  String get dormant => 'Dormants';

  @override
  String get followUps => 'Relances';

  @override
  String get noStockData => 'Aucune donnée de stock';

  @override
  String get addProductsForForecasts =>
      'Ajoutez des produits pour voir les prévisions';

  @override
  String daysOfCoverage(int days, String rate) {
    return '$days jours de couverture · $rate/jour';
  }

  @override
  String get noRecentSales => 'Pas de ventes récentes';

  @override
  String orderUnits(int units) {
    return 'Commander $units unités';
  }

  @override
  String get rupture => 'Rupture';

  @override
  String get soon => 'Bientôt';

  @override
  String get noDormantProducts => 'Aucun produit dormant';

  @override
  String get allProductsSelling => 'Tous vos produits se vendent régulièrement';

  @override
  String get neverSold => 'Jamais vendu';

  @override
  String lastSaleDaysAgo(int days) {
    return 'Dernière vente il y a $days jours';
  }

  @override
  String get noCustomersYet => 'Aucun client';

  @override
  String get addCustomersForScores =>
      'Ajoutez des clients pour voir les scores';

  @override
  String get auditLog => 'Journal d\'audit';

  @override
  String get all => 'Tout';

  @override
  String get payments => 'Paiements';

  @override
  String get documents => 'Documents';

  @override
  String get logins => 'Connexions';

  @override
  String get reports => 'Rapports';

  @override
  String get ai => 'IA';

  @override
  String get connection => 'Connexion';

  @override
  String get saleCreatedAction => 'Vente créée';

  @override
  String get purchaseRecordedAction => 'Achat enregistré';

  @override
  String get paymentRecordedAction => 'Paiement enregistré';

  @override
  String get stockMovementAction => 'Mouvement de stock';

  @override
  String get documentValidatedAction => 'Document validé';

  @override
  String get aiQueryAction => 'Question IA';

  @override
  String get reportGeneratedAction => 'Rapport généré';

  @override
  String get noActionsRecorded => 'Aucune action enregistrée';

  @override
  String get noActionsOfThisType => 'Aucune action de ce type';

  @override
  String get restrictedAccess => 'Accès restreint';

  @override
  String get system => 'Système';

  @override
  String get language => 'Langue';

  @override
  String get english => 'English';

  @override
  String get french => 'Français';

  @override
  String get days => 'j';

  @override
  String get search => 'Rechercher';

  @override
  String get searchProducts => 'Rechercher un produit...';

  @override
  String get searchCustomers => 'Nom, téléphone…';

  @override
  String get searchSuppliers => 'Rechercher un fournisseur...';

  @override
  String get edit => 'Modifier';

  @override
  String get editProduct => 'Modifier le produit';

  @override
  String get deleteProduct => 'Supprimer le produit';

  @override
  String deleteConfirmTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get deleteConfirmMessage => 'Cette action est irréversible.';

  @override
  String get productInUse =>
      'Ce produit ne peut pas être supprimé car il est utilisé dans des ventes, achats ou mouvements de stock.';

  @override
  String get productDeleted => 'Produit supprimé';

  @override
  String get productUpdated => 'Produit modifié';

  @override
  String get currentStock => 'Stock actuel';

  @override
  String get inStock => 'en stock';

  @override
  String get details => 'Détails';

  @override
  String get barcode => 'Code-barres';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get tryDifferentSearch => 'Essayez un autre terme de recherche';

  @override
  String get customerDetails => 'Fiche client';

  @override
  String get supplierDetails => 'Fiche fournisseur';

  @override
  String get editCustomer => 'Modifier le client';

  @override
  String get editSupplier => 'Modifier le fournisseur';

  @override
  String get customerInUse =>
      'Ce client ne peut pas être supprimé car il a un historique de ventes.';

  @override
  String get supplierInUse =>
      'Ce fournisseur ne peut pas être supprimé car il a un historique d\'achats.';

  @override
  String get customerDeleted => 'Client supprimé';

  @override
  String get customerUpdated => 'Client modifié';

  @override
  String get address => 'Adresse';

  @override
  String get totalPurchases => 'Total des achats';

  @override
  String get outstandingBalance => 'Solde dû';

  @override
  String get orders => 'Commandes';

  @override
  String get lastOrder => 'Dernière commande';

  @override
  String get never => 'Jamais';

  @override
  String daysAgo(int days) {
    return 'il y a $days jours';
  }

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get creditUsage => 'Utilisation du crédit';

  @override
  String get creditLimitExceeded => 'Plafond de crédit dépassé';

  @override
  String get creditLimitNearlyReached => 'Plafond de crédit bientôt atteint';

  @override
  String get purchaseHistory => 'Historique des achats';

  @override
  String get noPurchaseHistory => 'Aucun achat pour le moment';

  @override
  String get contact => 'Contact';

  @override
  String get callCustomer => 'Appeler';

  @override
  String get sendEmail => 'E-mail';

  @override
  String get paid => 'Payé';

  @override
  String get unpaid => 'Impayé';

  @override
  String get taxId => 'Matricule fiscale';

  @override
  String get contactPerson => 'Personne à contacter';

  @override
  String get paymentTerms => 'Conditions de paiement';

  @override
  String get paymentTermsCash => 'Comptant';

  @override
  String paymentTermsDays(int days) {
    return '$days jours';
  }

  @override
  String get bankAccount => 'Compte bancaire (RIB)';

  @override
  String get notes => 'Notes';

  @override
  String get customerType => 'Type de client';

  @override
  String get individual => 'Particulier';

  @override
  String get company => 'Entreprise';

  @override
  String get supplierDeleted => 'Fournisseur supprimé';

  @override
  String get supplierUpdated => 'Fournisseur modifié';

  @override
  String get amountOwed => 'Montant dû';

  @override
  String get leadTime => 'Délai de livraison';

  @override
  String get deliveryReliability => 'Fiabilité des livraisons';

  @override
  String get noDeliveryData => 'Pas encore de données de livraison';

  @override
  String onTimeDeliveries(int onTime, int total) {
    return '$onTime sur $total à l\'heure';
  }

  @override
  String get reference => 'Référence';

  @override
  String get commercialInfo => 'Informations commerciales';

  @override
  String get totalOrders => 'Total des commandes';

  @override
  String get menu => 'Menu';

  @override
  String get roleAdmin => 'Administrateur';

  @override
  String get roleFinance => 'Responsable finance';

  @override
  String get roleStock => 'Responsable stock';

  @override
  String get roleCommercial => 'Commercial';

  @override
  String get roleEmployee => 'Employé';

  @override
  String get roleAuditor => 'Auditeur';

  @override
  String get business => 'Activité';

  @override
  String get intelligence => 'Intelligence';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Paramètres';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmMessage => 'Vous devrez vous reconnecter.';

  @override
  String get goodMorning => 'Bonjour';

  @override
  String get goodAfternoon => 'Bon après-midi';

  @override
  String get goodEvening => 'Bonsoir';

  @override
  String get thisMonth => 'Ce mois-ci';

  @override
  String get vsLastMonth => 'vs mois dernier';

  @override
  String get noComparison => 'Pas de comparaison';

  @override
  String get stockValue => 'Valeur du stock';

  @override
  String get salesThisMonth => 'Ventes ce mois-ci';

  @override
  String get revenueTrend => 'CA HT (30 derniers jours)';

  @override
  String get topProducts => 'Meilleurs produits';

  @override
  String get noSalesYet => 'Aucune vente enregistrée';

  @override
  String get alerts => 'Alertes';

  @override
  String get noAlerts => 'Rien ne requiert votre attention';

  @override
  String get allGood => 'Tout va bien';

  @override
  String lowStockAlert(String name) {
    return '$name est en rupture de stock';
  }

  @override
  String lowStockWarning(String name, int qty) {
    return '$name : plus que $qty en stock';
  }

  @override
  String creditExceededAlert(String name) {
    return '$name dépasse son plafond de crédit';
  }

  @override
  String overduePaymentAlert(String name, int days) {
    return '$name : $days jours de retard';
  }

  @override
  String get recentActivity => 'Activité récente';

  @override
  String get noActivity => 'Aucune activité';

  @override
  String get sale => 'Vente';

  @override
  String get purchase => 'Achat';

  @override
  String get quickActions => 'Actions rapides';

  @override
  String unitsSold(int qty) {
    return '$qty vendus';
  }

  @override
  String get sku => 'Référence (SKU)';

  @override
  String get description => 'Description';

  @override
  String get category => 'Catégorie';

  @override
  String get categories => 'Catégories';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get editCategory => 'Modifier la catégorie';

  @override
  String get categoryInUse =>
      'Cette catégorie ne peut pas être supprimée car des produits l\'utilisent.';

  @override
  String get categoryDeleted => 'Catégorie supprimée';

  @override
  String get noCategories => 'Aucune catégorie';

  @override
  String get noCategory => 'Sans catégorie';

  @override
  String productCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
      zero: 'Aucun produit',
    );
    return '$_temp0';
  }

  @override
  String get color => 'Couleur';

  @override
  String get vatRate => 'Taux de TVA';

  @override
  String get maxThreshold => 'Seuil maximum';

  @override
  String get shelfLocation => 'Emplacement';

  @override
  String get defaultSupplier => 'Fournisseur par défaut';

  @override
  String get saleUnit => 'Unité de vente';

  @override
  String get purchaseUnit => 'Unité d\'achat';

  @override
  String get unitsPerPurchase => 'Unités par unité d\'achat';

  @override
  String get active => 'Actif';

  @override
  String get inactive => 'Inactif';

  @override
  String get productActive => 'Produit actif';

  @override
  String get generalInfo => 'Informations générales';

  @override
  String get pricingAndVat => 'Prix & TVA';

  @override
  String get stockSettings => 'Paramètres de stock';

  @override
  String get unitsAndPackaging => 'Unités & conditionnement';

  @override
  String get productDetails => 'Fiche produit';

  @override
  String get stockHistory => 'Historique du stock';

  @override
  String get noStockHistory => 'Aucun mouvement de stock';

  @override
  String get priceHt => 'Prix HT';

  @override
  String get priceTtc => 'Prix TTC';

  @override
  String get marginAmount => 'Marge';

  @override
  String get filterByCategory => 'Filtrer par catégorie';

  @override
  String get allCategories => 'Toutes les catégories';

  @override
  String get showInactive => 'Afficher les inactifs';

  @override
  String get subtotalHt => 'Sous-total HT';

  @override
  String get totalVat => 'TVA';

  @override
  String get totalTtc => 'Total TTC';

  @override
  String get dueDate => 'Échéance';

  @override
  String get expectedDate => 'Livraison prévue';

  @override
  String get receivedDate => 'Reçu le';

  @override
  String get markAsReceived => 'Marquer comme reçu';

  @override
  String get purchaseReceived => 'Achat réceptionné';

  @override
  String get alreadyReceived => 'Cet achat est déjà réceptionné';

  @override
  String get overdue => 'En retard';

  @override
  String dueIn(int days) {
    return 'Échéance dans $days jours';
  }

  @override
  String get dueToday => 'Échéance aujourd\'hui';

  @override
  String get pendingDelivery => 'En attente de livraison';

  @override
  String get lineVat => 'TVA';

  @override
  String get invoiceDetails => 'Détails de la facture';

  @override
  String get optional => 'optionnel';

  @override
  String get searchSales => 'Rechercher une vente...';

  @override
  String get searchPurchases => 'Rechercher un achat...';

  @override
  String get editSale => 'Modifier la vente';

  @override
  String get editPurchase => 'Modifier l\'achat';

  @override
  String get saleHasPayments =>
      'Cette vente ne peut pas être modifiée ou annulée car des paiements y sont enregistrés.';

  @override
  String get purchaseHasPayments =>
      'Cet achat ne peut pas être modifié ou annulé car des paiements y sont enregistrés.';

  @override
  String get saleDeleted => 'Vente supprimée';

  @override
  String get saleUpdated => 'Vente modifiée';

  @override
  String get purchaseDeleted => 'Achat supprimé';

  @override
  String get purchaseUpdated => 'Achat modifié';

  @override
  String get stockWillBeRestored => 'Le stock sera restauré.';

  @override
  String get searchWarehouses => 'Rechercher un dépôt...';

  @override
  String get newWarehouse => 'Nouveau dépôt';

  @override
  String get editWarehouse => 'Modifier le dépôt';

  @override
  String get warehouseInUse =>
      'Ce dépôt ne peut pas être supprimé car il contient des mouvements de stock.';

  @override
  String get warehouseDeleted => 'Dépôt supprimé';

  @override
  String get warehouseUpdated => 'Dépôt modifié';

  @override
  String get code => 'Code';

  @override
  String get manager => 'Responsable';

  @override
  String get totalUnits => 'Unités en stock';

  @override
  String get distinctProducts => 'Produits';

  @override
  String get warehouseActive => 'Dépôt actif';

  @override
  String get users => 'Utilisateurs';

  @override
  String get user => 'Utilisateur';

  @override
  String get newUser => 'Nouvel utilisateur';

  @override
  String get editUser => 'Modifier l\'utilisateur';

  @override
  String get searchUsers => 'Rechercher un utilisateur...';

  @override
  String get noUsers => 'Aucun utilisateur';

  @override
  String get fullName => 'Nom complet';

  @override
  String get role => 'Rôle';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get resetPassword => 'Réinitialiser le mot de passe';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get passwordChanged => 'Mot de passe modifié';

  @override
  String get passwordReset => 'Mot de passe réinitialisé';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get wrongPassword => 'Le mot de passe actuel est incorrect';

  @override
  String get emailTaken => 'Cet e-mail est déjà utilisé';

  @override
  String get invalidEmail => 'Adresse e-mail invalide';

  @override
  String get lastAdmin =>
      'Vous ne pouvez pas retirer le dernier administrateur';

  @override
  String get cannotDeleteSelf =>
      'Vous ne pouvez pas supprimer votre propre compte';

  @override
  String get userHasActivity =>
      'Cet utilisateur ne peut pas être supprimé car il a de l\'activité dans le système. Désactivez-le plutôt.';

  @override
  String get userCreated => 'Utilisateur créé';

  @override
  String get userUpdated => 'Utilisateur modifié';

  @override
  String get userDeleted => 'Utilisateur supprimé';

  @override
  String get userActive => 'Compte actif';

  @override
  String get neverLoggedIn => 'Jamais connecté';

  @override
  String get lastLogin => 'Dernière connexion';

  @override
  String get myProfile => 'Mon profil';

  @override
  String get accountSecurity => 'Sécurité du compte';

  @override
  String get accessRights => 'Droits d\'accès';

  @override
  String permissionsCount(int count) {
    return '$count permissions';
  }

  @override
  String get accountDisabled =>
      'Ce compte a été désactivé. Contactez votre administrateur.';

  @override
  String get forbidden => 'Vous n\'avez pas la permission de faire cela';

  @override
  String get signUp => 'Créer un compte';

  @override
  String get signUpSubtitle => 'Installez votre entreprise sur Forever One';

  @override
  String get noAccountYet => 'Pas encore de compte ?';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String get backToLogin => 'Se connecter';

  @override
  String get companyName => 'Nom de l\'entreprise';

  @override
  String get yourName => 'Votre nom';

  @override
  String get city => 'Ville';

  @override
  String get mainWarehouse => 'Dépôt principal';

  @override
  String get createMyAccount => 'Créer mon compte';

  @override
  String get accountCreated => 'Bienvenue sur Forever One';

  @override
  String get registrationFailed =>
      'L\'inscription a échoué, veuillez réessayer';

  @override
  String get companyInfo => 'Votre entreprise';

  @override
  String get yourAccount => 'Votre compte';

  @override
  String get signUpDisclaimer =>
      'Vous serez l\'administrateur de cette entreprise';

  @override
  String get searchCategories => 'Rechercher une catégorie...';

  @override
  String get partiallyPaid => 'Partiellement payé';

  @override
  String get exclVatShort => 'HT';

  @override
  String reasonOwes(String amount) {
    return 'Doit $amount';
  }

  @override
  String reasonNoPurchase(int days) {
    return 'Aucun achat depuis $days jours';
  }

  @override
  String get reasonUpToDate => 'À jour';

  @override
  String get followUpScore => 'Score de relance';

  @override
  String dueOn(String date) {
    return 'Échéance le $date';
  }

  @override
  String expectedOn(String date) {
    return 'Prévu le $date';
  }

  @override
  String receivedOn(String date) {
    return 'Reçu le $date';
  }

  @override
  String unitsInStock(int count) {
    return '$count unités en stock';
  }

  @override
  String get reasonNeverPurchased => 'Aucun achat enregistré';

  @override
  String auditCreated(String entity) {
    return 'Création · $entity';
  }

  @override
  String auditUpdated(String entity) {
    return 'Modification · $entity';
  }

  @override
  String auditDeleted(String entity) {
    return 'Suppression · $entity';
  }

  @override
  String get retry => 'Réessayer';

  @override
  String get aiNoKey =>
      'L\'assistant IA n\'est pas encore configuré. Demandez à votre administrateur d\'ajouter la clé API.';

  @override
  String get aiQuota =>
      'L\'assistant IA a atteint sa limite d\'utilisation. Réessayez plus tard.';

  @override
  String get aiNetwork =>
      'Impossible de joindre l\'assistant IA. Vérifiez la connexion et réessayez.';

  @override
  String get aiBlocked => 'L\'assistant n\'a pas pu répondre à cette question.';

  @override
  String get aiUnavailable => 'L\'assistant IA est momentanément indisponible.';

  @override
  String andOtherProducts(int count) {
    return 'et $count autres produits';
  }

  @override
  String get localData => 'Données locales';

  @override
  String get back => 'Retour';

  @override
  String get openMenu => 'Ouvrir le menu';

  @override
  String get loading => 'Chargement';

  @override
  String get collapseSidebar => 'Réduire le menu';

  @override
  String get expandSidebar => 'Développer le menu';

  @override
  String get serverUnreachable =>
      'Impossible de joindre le serveur. Vérifiez votre connexion et réessayez.';

  @override
  String get loadFailedTitle => 'Impossible de charger cette page';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get close => 'Fermer';

  @override
  String get moreActions => 'Plus d\'actions';

  @override
  String get send => 'Envoyer';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get removeLine => 'Supprimer la ligne';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get noNotifications => 'Tout est à jour';

  @override
  String get noNotificationsHint =>
      'Les alertes de stock, de paiement et de livraison apparaîtront ici.';

  @override
  String get notifOutOfStock => 'Rupture de stock';

  @override
  String get notifLowStock => 'Stock faible';

  @override
  String get notifOverduePayments => 'Paiements clients en retard';

  @override
  String get notifCreditExceeded => 'Plafond de crédit dépassé';

  @override
  String get notifSupplierPaymentsDue => 'Paiements fournisseurs à échéance';

  @override
  String get notifPendingDeliveries => 'Livraisons en attente';

  @override
  String notifStockLeft(String count, String min) {
    return 'Reste $count · minimum $min';
  }

  @override
  String notifDaysOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de retard',
      one: '1 jour de retard',
    );
    return '$_temp0';
  }

  @override
  String notifDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Échéance dans $days jours',
      one: 'Échéance demain',
    );
    return '$_temp0';
  }

  @override
  String get notifDueToday => 'Échéance aujourd\'hui';

  @override
  String notifExpectedInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Attendue dans $days jours',
      one: 'Attendue demain',
      zero: 'Attendue aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String notifDeliveryLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de retard',
      one: '1 jour de retard',
    );
    return '$_temp0';
  }

  @override
  String get notifNoDate => 'Sans date de livraison';

  @override
  String notifOverLimit(String limit) {
    return 'Plafond $limit';
  }

  @override
  String alertsBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertes',
      one: '1 alerte',
    );
    return '$_temp0';
  }

  @override
  String alertsOutOfStock(int count) {
    return '$count en rupture';
  }

  @override
  String alertsLowStock(int count) {
    return '$count stock faible';
  }

  @override
  String alertsOverdue(int count) {
    return '$count paiements en retard';
  }

  @override
  String alertsOther(int count) {
    return '$count autres';
  }

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabCopilot => 'Copilote';

  @override
  String get addProduct => 'Ajouter un produit';

  @override
  String get scanShort => 'Scanner';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get revenueThisMonth => 'CA HT du mois';

  @override
  String get downloadPdfReport => 'Télécharger le rapport PDF';

  @override
  String get colVat => 'TVA';

  @override
  String get colMargin => 'Marge';

  @override
  String get colBalance => 'Solde';

  @override
  String get colProducts => 'Produits';

  @override
  String get colPriceInclVat => 'Prix TTC';

  @override
  String get colTotalInclVat => 'Total TTC';

  @override
  String get colSku => 'Réf.';

  @override
  String get statusOutOfStock => 'Rupture';

  @override
  String get statusLowStock => 'Stock faible';

  @override
  String get statusUpToDate => 'À jour';

  @override
  String get statusOverLimit => 'Plafond dépassé';

  @override
  String get statusToPay => 'À payer';

  @override
  String get statusPendingDelivery => 'Livraison en attente';

  @override
  String get statusNoBalance => 'Soldé';

  @override
  String get statusLateDelivery => 'Livraison en retard';

  @override
  String get requiredField => 'Obligatoire';

  @override
  String get lines => 'Lignes';

  @override
  String get qtyShort => 'Qté';

  @override
  String get removeLineTooltip => 'Supprimer la ligne';

  @override
  String get minimum => 'Min.';

  @override
  String get suggestedOrder => 'À commander';

  @override
  String get lastSale => 'Dernière vente';

  @override
  String get score => 'Score';

  @override
  String get errGeneric => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get errNetwork =>
      'Impossible de joindre le serveur. Vérifiez votre connexion.';

  @override
  String get errLoadFailed => 'Impossible de charger les données.';

  @override
  String get errSaveFailed => 'Impossible d\'enregistrer les modifications.';

  @override
  String get errDeleteFailed => 'Impossible de supprimer cet élément.';

  @override
  String get errInvalidCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get errLoginFailed => 'La connexion a échoué. Veuillez réessayer.';

  @override
  String get errSessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get errMissingFields =>
      'Des informations obligatoires sont manquantes.';

  @override
  String errFieldRequired(String field) {
    return 'Le champ $field est obligatoire.';
  }

  @override
  String get errNameRequired => 'Un nom est obligatoire.';

  @override
  String get errLinesRequired => 'Ajoutez au moins une ligne.';

  @override
  String get errNotFound => 'Cet élément n\'existe plus.';

  @override
  String get errInvalidRole => 'Ce rôle n\'est pas valide.';

  @override
  String get errInvalidPaymentTarget =>
      'Un paiement concerne une vente ou un achat, pas les deux.';

  @override
  String get errNoImage => 'Aucune image reçue.';

  @override
  String get errUploadFailed => 'L\'image n\'a pas pu être enregistrée.';

  @override
  String get purchaseAlreadyReceived => 'Cet achat a déjà été réceptionné.';

  @override
  String get reportReady => 'Rapport téléchargé';

  @override
  String get reportFailed =>
      'Impossible de générer le rapport. Veuillez réessayer.';

  @override
  String get auditSignedIn => 'Connexion';

  @override
  String get auditProfileUpdated => 'Profil modifié';

  @override
  String tableResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String tableRange(int from, int to, int total) {
    return '$from–$to sur $total';
  }

  @override
  String get previousPage => 'Page précédente';

  @override
  String get nextPage => 'Page suivante';

  @override
  String get filterAll => 'Tous';

  @override
  String get periodThisMonth => 'Ce mois-ci';

  @override
  String get periodLast30Days => '30 derniers jours';

  @override
  String get periodAll => 'Toute la période';

  @override
  String get statusReorderSoon => 'À recommander';

  @override
  String get activeFilter => 'Actif';

  @override
  String get navGroupSales => 'Ventes';

  @override
  String get navGroupPurchasing => 'Achats';

  @override
  String get navGroupInventory => 'Stock';

  @override
  String get navGroupIntelligence => 'Intelligence';

  @override
  String get navGroupAdmin => 'Administration';

  @override
  String get askAi => 'Demander à l\'IA';

  @override
  String get openProfile => 'Ouvrir mon profil';

  @override
  String get statInvoiced => 'Facturé · TTC';

  @override
  String get statPurchased => 'Acheté';

  @override
  String get toCollect => 'À encaisser · TTC';

  @override
  String issuedOn(String date) {
    return 'Émise le $date';
  }

  @override
  String get period7d => '7 j';

  @override
  String get period30d => '30 j';

  @override
  String get period90d => '90 j';

  @override
  String get period12m => '12 m';

  @override
  String get chartPeriod => 'Période du graphique';

  @override
  String get thisPeriod => 'Cette période';

  @override
  String get previousPeriod => 'Période précédente';

  @override
  String get netPosition => 'Position nette · TTC';

  @override
  String get needsAttention => 'À traiter';

  @override
  String get allClear => 'Rien à traiter pour le moment.';

  @override
  String get noSalesInPeriod => 'Aucune vente sur cette période';

  @override
  String get chartLoadFailed => 'Impossible de charger cette période.';

  @override
  String overdueInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count factures en retard',
      one: '1 facture en retard',
      zero: 'Aucune facture en retard',
    );
    return '$_temp0';
  }

  @override
  String lowStockProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits à recommander',
      one: '1 produit à recommander',
      zero: 'Tout est en stock',
    );
    return '$_temp0';
  }

  @override
  String revenueTrendLabel(String amount) {
    return 'Évolution du CA HT, $amount sur la période';
  }

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get cashPosition => 'Trésorerie';

  @override
  String get moreShort => 'Plus';

  @override
  String get toReorder => 'À recommander';

  @override
  String get lowOrOutOfStock => 'Faible ou en rupture';

  @override
  String get tabStock => 'Stock';

  @override
  String get yesterday => 'Hier';

  @override
  String get earlier => 'Plus tôt';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get sortBy => 'Trier par';

  @override
  String get callAction => 'Appeler';

  @override
  String get emailAction => 'E-mail';

  @override
  String get messageAction => 'Message';

  @override
  String stockLeft(String count) {
    return '$count restants';
  }

  @override
  String get owesYouMost => 'Vous doivent le plus';

  @override
  String get oldestSupplierBills => 'Factures fournisseurs les plus anciennes';

  @override
  String get suppliersToPayFirst => 'Fournisseurs à payer en premier';

  @override
  String get reportTypeDirector => 'Rapport de direction';

  @override
  String auditEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '1 entrée',
    );
    return '$_temp0';
  }

  @override
  String auditEntriesFiltered(int shown, int total) {
    return '$shown sur $total entrées';
  }

  @override
  String get statusInStock => 'En stock';

  @override
  String get statusDelivered => 'Livré';

  @override
  String get scanCode => 'Scanner un code';

  @override
  String get emailAddress => 'Adresse e-mail';

  @override
  String get cityHint => 'ex. Sfax';

  @override
  String get phoneHint => 'ex. 74 123 456';

  @override
  String get emailHint => 'ex. nom@entreprise.tn';

  @override
  String get viewAll => 'Voir tout';

  @override
  String get copilot => 'Copilote';

  @override
  String get productsAndCategories => 'Produits et catégories';

  @override
  String get notifLateDeliveries => 'Livraisons en retard';

  @override
  String get pdfReport => 'Rapport PDF';

  @override
  String notifExpectedLate(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de retard',
      one: '1 jour de retard',
    );
    return 'attendue le $date, $_temp0';
  }

  @override
  String overduePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements en retard',
      one: '1 paiement en retard',
      zero: 'Aucun paiement en retard',
    );
    return '$_temp0';
  }

  @override
  String get sortNewestFirst => 'plus récent d\'abord';

  @override
  String get sortOldestFirst => 'plus ancien d\'abord';

  @override
  String reasonOwesOverdue(String amount, String overdue, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de retard',
      one: '1 jour de retard',
    );
    return 'Doit $amount · dont $overdue en retard, $_temp0';
  }

  @override
  String reasonOwesNotDue(String amount) {
    return 'Doit $amount · pas encore échu';
  }

  @override
  String get alreadyCancelled => 'Ce document est déjà annulé.';

  @override
  String get cancelSale => 'Annuler la vente';

  @override
  String cancelSaleTitle(String number) {
    return 'Annuler $number ?';
  }

  @override
  String get cancelSaleMessage =>
      'La facture reste enregistrée avec son numéro et passe à Annulée. Un avoir est émis et le stock est remis.';

  @override
  String get cancelReasonLabel => 'Motif (obligatoire)';

  @override
  String get cancelReasonRequired => 'Indiquez un motif';

  @override
  String get keepSale => 'Garder la vente';

  @override
  String saleCancelled(String number) {
    return 'Vente annulée · avoir $number';
  }

  @override
  String get creditNote => 'Avoir';

  @override
  String get cancelReason => 'Motif';

  @override
  String get cancelPurchase => 'Annuler l\'achat';

  @override
  String cancelPurchaseTitle(String number) {
    return 'Annuler $number ?';
  }

  @override
  String get cancelPurchaseMessage =>
      'La commande reste enregistrée avec son numéro et passe à Annulée. Les marchandises déjà reçues sortent à nouveau du stock.';

  @override
  String get keepPurchase => 'Garder l\'achat';

  @override
  String get purchaseCancelled => 'Achat annulé';

  @override
  String get movementReturn => 'Retour';

  @override
  String get toCollectShort => 'À encaisser';

  @override
  String get inclVat => 'TTC';

  @override
  String movementReturnNote(String number) {
    return 'Retour · $number annulée';
  }

  @override
  String get saleCancelledAction => 'Vente annulée';

  @override
  String get sortOldestSaleFirst => 'Vente la plus ancienne d\'abord';

  @override
  String get sortNewestSaleFirst => 'Vente la plus récente d\'abord';

  @override
  String get sortHighestFirst => 'décroissant';

  @override
  String get sortLowestFirst => 'croissant';

  @override
  String get sortAZ => 'A → Z';

  @override
  String get sortZA => 'Z → A';

  @override
  String salesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ventes',
      one: '1 vente',
    );
    return '$_temp0';
  }

  @override
  String customersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$_temp0';
  }

  @override
  String purchasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count achats',
      one: '1 achat',
    );
    return '$_temp0';
  }

  @override
  String suppliersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fournisseurs',
      one: '1 fournisseur',
    );
    return '$_temp0';
  }

  @override
  String warehousesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépôts',
      one: '1 dépôt',
    );
    return '$_temp0';
  }

  @override
  String usersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count utilisateurs',
      one: '1 utilisateur',
    );
    return '$_temp0';
  }

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catégories',
      one: '1 catégorie',
    );
    return '$_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
    );
    return '$_temp0';
  }

  @override
  String overdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'En retard · $days jours',
      one: 'En retard · 1 jour',
      zero: 'En retard',
    );
    return '$_temp0';
  }

  @override
  String get totalAmount => 'Montant total';

  @override
  String get lineItems => 'Lignes';

  @override
  String get change => 'Modifier';

  @override
  String get selectCustomer => 'Choisir un client';

  @override
  String get selectWarehouse => 'Choisir un dépôt';

  @override
  String get selectProduct => 'Choisir un produit';

  @override
  String get addAction => 'Ajouter';

  @override
  String customerOwes(String amount) {
    return 'Doit $amount';
  }

  @override
  String customerLimit(String amount) {
    return 'plafond $amount';
  }

  @override
  String get nothingOwed => 'Aucun impayé';

  @override
  String inStockN(int count) {
    return '$count en stock';
  }

  @override
  String onlyNInStock(int count) {
    return 'Plus que $count en stock';
  }

  @override
  String get decrease => 'Diminuer';

  @override
  String get increase => 'Augmenter';

  @override
  String get chooseAction => 'Choisir';

  @override
  String get searchByNameOrCode => 'Nom ou code';

  @override
  String get productCode => 'Code produit';

  @override
  String minimumN(int count) {
    return 'Minimum $count';
  }

  @override
  String unitsOf(String unit, int count) {
    return '$unit de $count';
  }

  @override
  String get selectWarehouse2 => 'Choisir un dépôt';

  @override
  String get enterQuantity => 'Saisir la quantité';

  @override
  String get reasonNotes => 'Motif / notes';

  @override
  String get reasonHint => 'Ajoutez une référence ou un motif…';

  @override
  String get hintProductName => 'Nom du produit';

  @override
  String get hintDescription => 'Description facultative';

  @override
  String get hintSaleUnit => 'ex. pièce, bouteille, kg';

  @override
  String get hintPurchaseUnit => 'ex. carton, pack, sac';

  @override
  String get hintUnitsPer => 'ex. 12';

  @override
  String get hintShelf => 'ex. Rayon A3';

  @override
  String get hintNotes => 'Notes supplémentaires…';

  @override
  String get noSupplier => 'Aucun fournisseur';

  @override
  String get hintCategoryName => 'ex. Conserves';

  @override
  String get hintWarehouseName => 'ex. Magasin principal';

  @override
  String get hintWarehouseCode => 'ex. WH-02';

  @override
  String get hintLocation => 'ex. Sfax, Route de Tunis';

  @override
  String get hintAddress => 'Rue, ville';

  @override
  String get hintManager => 'Nom du responsable';

  @override
  String get hintPhone => 'ex. 20 123 456';

  @override
  String amountOfLimit(String amount, String limit) {
    return '$amount sur $limit';
  }

  @override
  String get purchasesPerMonth => 'Achats par mois';

  @override
  String get recentInvoices => 'Factures récentes';

  @override
  String get hintBusinessName => 'Nom de la société ou de la personne';

  @override
  String get hintEmail => 'nom@societe.tn';

  @override
  String get selectSupplier => 'Choisir un fournisseur';

  @override
  String get delivery => 'Livraison';

  @override
  String get hintSupplierName => 'Nom de la société';

  @override
  String get hintContactPerson => 'Personne à contacter';

  @override
  String chipStock(int count) {
    return 'stock $count';
  }

  @override
  String chipMin(int count) {
    return 'min $count';
  }

  @override
  String chipToOrder(String value) {
    return 'à commander $value';
  }

  @override
  String get scanTipFlat => 'Posez la facture sur une surface plane';

  @override
  String get scanTipLight => 'Utilisez un bon éclairage';

  @override
  String get scanTipTotal => 'Vérifiez que le total est visible';

  @override
  String get scanAnother => 'Scanner un autre';

  @override
  String get dateFormatHint => 'jj/mm/aaaa';

  @override
  String get hintFullName => 'Prénom et nom';

  @override
  String get hintPasswordMin => '8 caractères minimum';

  @override
  String get sortAndFilter => 'Trier et filtrer';

  @override
  String get resetFilters => 'Réinitialiser';

  @override
  String showResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count résultats',
      one: 'Afficher 1 résultat',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String get scanProductTitle => 'Scanner un produit';

  @override
  String get scanProductHint =>
      'Visez le code-barres du produit avec la caméra';

  @override
  String get cameraDenied =>
      'L\'accès à la caméra est désactivé. Autorisez-le dans les réglages du téléphone pour scanner les codes-barres.';

  @override
  String get cameraUnavailable =>
      'La caméra ne peut pas être ouverte sur cet appareil.';

  @override
  String get flashlight => 'Lampe torche';

  @override
  String noProductForCode(String code) {
    return 'Aucun produit n\'a le code $code.';
  }

  @override
  String revenueLastDays(int days) {
    return 'CA HT · $days derniers jours';
  }

  @override
  String get revenueLast12Months => 'CA HT · 12 derniers mois';

  @override
  String vsPreviousDays(int days) {
    return 'vs $days jours précédents';
  }

  @override
  String get vsPrevious12Months => 'vs 12 mois précédents';

  @override
  String productSavedWithCode(String code) {
    return 'Produit enregistré · code $code';
  }

  @override
  String get productCodeAutoHint => 'Automatique si laissé vide';

  @override
  String get skuTaken =>
      'Ce code produit est déjà utilisé par un autre produit.';

  @override
  String saleCreatedNumber(String number, String total) {
    return 'Vente $number créée · Total $total DT';
  }

  @override
  String purchaseRecordedNumber(String number, String total) {
    return 'Achat $number enregistré · Total $total DT';
  }

  @override
  String get inclVatShort => 'TTC';

  @override
  String get rowActionsHint =>
      'Appuyez longuement sur une ligne pour plus d\'actions';

  @override
  String get recentMovements => 'Mouvements récents';

  @override
  String get reportPreparing =>
      'Préparation du rapport PDF… cela peut prendre environ 15 secondes';

  @override
  String get movementFromSale => 'Vente';

  @override
  String get movementFromPurchase => 'Achat';

  @override
  String get logoutConfirmAction => 'Se déconnecter';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String notifInvoicesOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count factures en retard',
      one: '1 facture en retard',
    );
    return '$_temp0';
  }

  @override
  String get leavePageTitle => 'Quitter cette page ?';

  @override
  String get leavePageBody => 'Votre saisie sera perdue.';

  @override
  String get leavePage => 'Quitter';

  @override
  String get pagePrevious => 'Précédent';

  @override
  String get pageNext => 'Suivant';

  @override
  String get openInvoice => 'Ouvrir la facture';

  @override
  String get colType => 'Type';

  @override
  String get colSource => 'Origine';

  @override
  String get openProduct => 'Ouvrir le produit';

  @override
  String get purchaseDetails => 'Détails de l\'achat';

  @override
  String get openCustomer => 'Ouvrir le client';

  @override
  String get openSupplier => 'Ouvrir le fournisseur';

  @override
  String get colCoverage => 'Jours de couverture';

  @override
  String get colDailySales => 'Ventes par jour';

  @override
  String perDayRate(Object value) {
    return '$value/jour';
  }

  @override
  String get colAction => 'Action';

  @override
  String get colDetails => 'Détails';

  @override
  String get colDateTime => 'Date et heure';

  @override
  String get colInvoice => 'Facture';

  @override
  String get colOrder => 'Commande';

  @override
  String alertsOverdueCustomers(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients en retard',
      one: '1 client en retard',
    );
    return '$_temp0';
  }

  @override
  String alertsLateDeliveries(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livraisons en retard',
      one: '1 livraison en retard',
    );
    return '$_temp0';
  }

  @override
  String alertsOverLimit(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients au-dessus du plafond',
      one: '1 client au-dessus du plafond',
    );
    return '$_temp0';
  }

  @override
  String alertsSupplierBills(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count factures fournisseur à payer',
      one: '1 facture fournisseur à payer',
    );
    return '$_temp0';
  }

  @override
  String alertsExpectedDeliveries(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livraisons attendues',
      one: '1 livraison attendue',
    );
    return '$_temp0';
  }

  @override
  String get noAccessTitle => 'Vous n\'avez pas accès à cette page';

  @override
  String get noAccessBody =>
      'Votre rôle n\'inclut pas cette page. Si vous en avez besoin, demandez à un administrateur.';

  @override
  String get backToHome => 'Retour à l\'accueil';

  @override
  String get tabMovements => 'Mouvements';

  @override
  String get correctAction => 'Corriger';

  @override
  String correctSaleTitle(String number) {
    return 'Corriger $number ?';
  }

  @override
  String get correctSaleMessage =>
      'Une facture confirmée ne se modifie pas. Corriger l\'annule (avoir, retour en stock) et ouvre une nouvelle vente avec les mêmes lignes. Corrigez-les et confirmez : la nouvelle facture prend le numéro suivant.';

  @override
  String correctPurchaseTitle(String number) {
    return 'Corriger $number ?';
  }

  @override
  String get correctPurchaseMessage =>
      'Un achat reçu ne se modifie pas. Corriger l\'annule (son stock ressort) et ouvre un nouvel achat avec les mêmes lignes. Corrigez-les et confirmez : la nouvelle commande prend le numéro suivant.';

  @override
  String correctingSaleBanner(String number, String creditNote) {
    return '$number est annulée (avoir $creditNote). Corrigez les lignes ci-dessous et confirmez la nouvelle facture.';
  }

  @override
  String correctingPurchaseBanner(String number) {
    return '$number est annulé. Corrigez les lignes ci-dessous et confirmez le nouvel achat.';
  }

  @override
  String correctsNote(String number) {
    return 'Corrige $number';
  }

  @override
  String get correctSaleTopTitle => 'Vente corrigée';

  @override
  String get correctPurchaseTopTitle => 'Achat corrigé';

  @override
  String get editNotes => 'Modifier les notes';

  @override
  String get noNotes => 'Aucune note';

  @override
  String get notesSaved => 'Notes enregistrées';

  @override
  String get creditNotePdf => 'Avoir (PDF)';

  @override
  String get creditNotePreparing => 'Préparation de l\'avoir…';

  @override
  String get creditNoteReady => 'Avoir prêt';

  @override
  String get creditNoteFailed =>
      'L\'avoir n\'a pas pu être téléchargé. Réessayez.';

  @override
  String get saleLocked =>
      'Une facture confirmée ne se modifie pas. Utilisez Corriger pour l\'annuler et en émettre une nouvelle.';

  @override
  String get purchaseLocked =>
      'Un achat reçu ne se modifie pas. Utilisez Corriger pour l\'annuler et en saisir un nouveau.';

  @override
  String get stampDuty => 'Timbre fiscal';

  @override
  String get docOpen => 'Ouvrir';

  @override
  String get docDownload => 'Télécharger';

  @override
  String get docShare => 'Partager';

  @override
  String get invoiceDocument => 'Facture';

  @override
  String get invoicePdf => 'Facture (PDF)';

  @override
  String get invoicePreparing => 'Préparation de la facture…';

  @override
  String get invoiceReady => 'Facture prête';

  @override
  String get invoiceFailed =>
      'La facture n\'a pas pu être téléchargée. Réessayez.';

  @override
  String documentSaved(String filename) {
    return '$filename enregistré';
  }

  @override
  String shareInvoiceText(String number) {
    return 'Facture $number';
  }

  @override
  String shareCreditNoteText(String number, String invoice) {
    return 'Avoir $number sur la facture $invoice';
  }

  @override
  String get companySettings => 'Entreprise';

  @override
  String get companySubtitle => 'Imprimée sur vos factures';

  @override
  String get companyHelp =>
      'Ces informations sont imprimées en haut de chaque facture et de chaque avoir.';

  @override
  String get companyIdentity => 'Nom et contact';

  @override
  String get companyLegal => 'Identifiants légaux';

  @override
  String get companyNameRequired => 'Saisissez le nom de l\'entreprise';

  @override
  String get taxIdMf => 'Matricule fiscal';

  @override
  String get tradeRegister => 'Registre de commerce (RC)';

  @override
  String get companySaved => 'Informations de l\'entreprise enregistrées';

  @override
  String get discardSaleTitle => 'Abandonner cette vente ?';

  @override
  String get discardPurchaseTitle => 'Abandonner cet achat ?';

  @override
  String get discardPaymentTitle => 'Abandonner ce paiement ?';

  @override
  String get discardMovementTitle => 'Abandonner ce mouvement ?';

  @override
  String get discardChangesTitle => 'Abandonner vos modifications ?';

  @override
  String get discardBody => 'Votre saisie sera perdue.';

  @override
  String get discardCorrectionBody =>
      'Votre saisie sera perdue et la facture annulée restera sans remplacement.';

  @override
  String get keepEditing => 'Continuer la saisie';

  @override
  String get discardAction => 'Abandonner';

  @override
  String stampDutySwitchHint(String amount) {
    return '$amount · par défaut pour les sociétés, pas pour les particuliers';
  }

  @override
  String get awaitingDelivery => 'En attente de livraison';

  @override
  String awaitingDeliveryLate(int count, int late) {
    return '$count · $late en retard';
  }

  @override
  String get errInvalidQuantity => 'Saisissez une quantité entière, 1 ou plus.';

  @override
  String get errInvalidAmount => 'Ce montant n\'est pas valide.';

  @override
  String get errInvalidNumber => 'Un des nombres n\'est pas valide.';

  @override
  String get errInvalidDate => 'Cette date n\'est pas valide.';

  @override
  String get errTextTooLong => 'Ce texte est trop long.';

  @override
  String get errInsufficientStock => 'Stock insuffisant dans ce dépôt.';

  @override
  String get errAmountAboveBalance => 'Ce montant dépasse le reste à payer.';

  @override
  String get errInvalidImage =>
      'Ce fichier n\'est pas une photo lisible par l\'application.';

  @override
  String get errServer => 'Le serveur a rencontré un problème. Réessayez.';

  @override
  String get dormantOne => 'Dormant';

  @override
  String labelValue(String label, String value) {
    return '$label : $value';
  }

  @override
  String get fromWarehouse => 'Dépôt de départ';

  @override
  String get toWarehouse => 'Dépôt d\'arrivée';

  @override
  String inThisWarehouse(int count) {
    return '$count dans ce dépôt';
  }

  @override
  String onlyInThisWarehouse(int count) {
    return 'Seulement $count dans ce dépôt';
  }

  @override
  String get countedQuantity => 'Quantité comptée';

  @override
  String get correctionCounted => 'Compté';

  @override
  String get correctionAdd => '+ Ajouter';

  @override
  String get correctionRemove => '− Retirer';

  @override
  String correctionPreview(int before, int after, String change) {
    return 'Stock ici : $before → $after ($change)';
  }

  @override
  String get correctionNoChange => 'Identique au stock : rien à corriger.';

  @override
  String get correctionReasonHint => 'ex. inventaire, casse, perte';

  @override
  String transferTo(String warehouse) {
    return 'Transfert vers $warehouse';
  }

  @override
  String transferFrom(String warehouse) {
    return 'Transfert depuis $warehouse';
  }

  @override
  String transferRecorded(String from, String to, int left, int arrived) {
    return 'Transféré · $from : $left · $to : $arrived';
  }

  @override
  String get needTwoWarehouses =>
      'Ajoutez un deuxième dépôt pour transférer du stock.';

  @override
  String get errSameWarehouse => 'Choisissez deux dépôts différents.';

  @override
  String get stockTransferAction => 'Transfert de stock';

  @override
  String get stockCorrectionAction => 'Correction de stock';

  @override
  String get purchaseStockUsed =>
      'Impossible d\'annuler cet achat : une partie des articles a déjà été vendue ou déplacée, le stock deviendrait négatif.';
}

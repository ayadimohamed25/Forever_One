// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Forever One';

  @override
  String get appTagline => 'AI operating system for small businesses';

  @override
  String get login => 'Login';

  @override
  String get loginSubtitle => 'Access your management space';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get logout => 'Logout';

  @override
  String get copyright => 'ForeverSoftware © 2026';

  @override
  String get dashboard => 'Dashboard';

  @override
  String welcome(String email) {
    return 'Welcome, $email';
  }

  @override
  String get revenue => 'Revenue excl. VAT';

  @override
  String get receivables => 'Receivables';

  @override
  String get payables => 'Payables';

  @override
  String get lowStockAlerts => 'Low stock alerts';

  @override
  String get management => 'Management';

  @override
  String get aiCopilot => 'AI Copilot';

  @override
  String get insights => 'Insights';

  @override
  String get generatePdfReport => 'Generate PDF report';

  @override
  String get products => 'Products';

  @override
  String get warehouses => 'Warehouses';

  @override
  String get movements => 'Stock movements';

  @override
  String get customers => 'Customers';

  @override
  String get suppliers => 'Suppliers';

  @override
  String get sales => 'Sales';

  @override
  String get purchases => 'Purchases';

  @override
  String get scanner => 'Scanner';

  @override
  String get audit => 'Audit';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get price => 'Price';

  @override
  String get cost => 'Cost';

  @override
  String get minThreshold => 'Min threshold';

  @override
  String get unit => 'Unit';

  @override
  String get quantity => 'Quantity';

  @override
  String get qty => 'Qty';

  @override
  String get note => 'Note';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get creditLimit => 'Credit limit';

  @override
  String get leadTimeDays => 'Lead time (days)';

  @override
  String get location => 'Location';

  @override
  String get date => 'Date';

  @override
  String get amount => 'Amount';

  @override
  String get total => 'Total';

  @override
  String get status => 'Status';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get confirm => 'Confirm';

  @override
  String get refresh => 'Refresh';

  @override
  String get delete => 'Delete';

  @override
  String get newProduct => 'New product';

  @override
  String get newCustomer => 'New customer';

  @override
  String get newSupplier => 'New supplier';

  @override
  String get newSale => 'New sale';

  @override
  String get newPurchase => 'New purchase';

  @override
  String get product => 'Product';

  @override
  String get customer => 'Customer';

  @override
  String get supplier => 'Supplier';

  @override
  String get warehouse => 'Warehouse';

  @override
  String get threshold => 'Threshold';

  @override
  String get margin => 'margin';

  @override
  String get creditLimitShort => 'Limit';

  @override
  String get noProducts => 'No products';

  @override
  String get noCustomers => 'No customers';

  @override
  String get noSuppliers => 'No suppliers';

  @override
  String get noSales => 'No sales';

  @override
  String get noPurchases => 'No purchases';

  @override
  String get noWarehouses => 'No warehouses';

  @override
  String get tapPlusToAdd => 'Tap + to add one';

  @override
  String get tapPlusToCreate => 'Tap + to create one';

  @override
  String get tapPlusToRecord => 'Tap + to record one';

  @override
  String get addProductLine => 'Add a product';

  @override
  String get noLines => 'No lines';

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String get addAtLeastOneProduct => 'Add at least one product';

  @override
  String get unitCost => 'Unit cost';

  @override
  String get confirmSale => 'Confirm sale';

  @override
  String get confirmPurchase => 'Confirm purchase';

  @override
  String saleCreated(String total) {
    return 'Sale created · Total $total DT';
  }

  @override
  String purchaseRecorded(String total) {
    return 'Purchase recorded · Total $total DT';
  }

  @override
  String get confirmed => 'Confirmed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get draft => 'Draft';

  @override
  String get received => 'Received';

  @override
  String get payment => 'Payment';

  @override
  String get movementType => 'Movement type';

  @override
  String get stockIn => 'In';

  @override
  String get stockOut => 'Out';

  @override
  String get transfer => 'Transfer';

  @override
  String get correction => 'Correction';

  @override
  String get recordMovement => 'Record movement';

  @override
  String get stockMovement => 'Stock movement';

  @override
  String movementRecorded(int stock) {
    return 'Movement recorded · Current stock: $stock';
  }

  @override
  String currentStockAfter(int stock) {
    return 'Current stock after movement: $stock';
  }

  @override
  String get paidInFull => 'Fully paid';

  @override
  String get balanceDue => 'Balance due';

  @override
  String get alreadyPaid => 'Already paid';

  @override
  String get remainingDue => 'Remaining due';

  @override
  String percentSettled(String percent) {
    return '$percent % settled';
  }

  @override
  String get recordPayment => 'Record payment';

  @override
  String get payFullAmount => 'Pay full amount';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get cash => 'Cash';

  @override
  String get bankTransfer => 'Bank transfer';

  @override
  String get check => 'Check';

  @override
  String get recordThePayment => 'Record payment';

  @override
  String get scanDocument => 'Scan a document';

  @override
  String get photographInvoice => 'Photograph an invoice';

  @override
  String get amountsExtractedAutomatically =>
      'Amounts will be extracted automatically';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get analyzingDocument => 'Analyzing document...';

  @override
  String get extractionReliable => 'Reliable extraction';

  @override
  String get verificationAdvised => 'Verification advised';

  @override
  String get verificationRequired => 'Verification required';

  @override
  String extractionConfidence(int confidence) {
    return 'Extraction confidence: $confidence %';
  }

  @override
  String get checkAndCorrect => 'Check and correct if needed';

  @override
  String get validateAndSave => 'Validate and save';

  @override
  String get rawExtractedText => 'Raw extracted text';

  @override
  String get noTextDetected => '(no text detected)';

  @override
  String get documentValidated => 'Document validated and saved';

  @override
  String get aiAssistant => 'Business assistant';

  @override
  String get askYourBusiness => 'Ask your business';

  @override
  String get askQuestionSubtitle =>
      'Ask a question about your sales, stock or customers';

  @override
  String get askYourQuestion => 'Ask your question...';

  @override
  String get analyzingData => 'Thinking…';

  @override
  String get suggestStockRupture => 'Which products risk running out?';

  @override
  String get suggestCustomerDebts => 'Which customers owe me money?';

  @override
  String get suggestActivitySummary => 'Give me a summary of my activity';

  @override
  String get insightsAndForecasts => 'Insights & forecasts';

  @override
  String get stock => 'Stock';

  @override
  String get dormant => 'Dormant';

  @override
  String get followUps => 'Follow-ups';

  @override
  String get noStockData => 'No stock data';

  @override
  String get addProductsForForecasts => 'Add products to see forecasts';

  @override
  String daysOfCoverage(int days, String rate) {
    return '$days days of coverage · $rate/day';
  }

  @override
  String get noRecentSales => 'No recent sales';

  @override
  String orderUnits(int units) {
    return 'Order $units units';
  }

  @override
  String get rupture => 'Out of stock';

  @override
  String get soon => 'Soon';

  @override
  String get noDormantProducts => 'No dormant products';

  @override
  String get allProductsSelling => 'All your products are selling regularly';

  @override
  String get neverSold => 'Never sold';

  @override
  String lastSaleDaysAgo(int days) {
    return 'Last sale $days days ago';
  }

  @override
  String get noCustomersYet => 'No customers';

  @override
  String get addCustomersForScores => 'Add customers to see scores';

  @override
  String get auditLog => 'Audit log';

  @override
  String get all => 'All';

  @override
  String get payments => 'Payments';

  @override
  String get documents => 'Documents';

  @override
  String get logins => 'Logins';

  @override
  String get reports => 'Reports';

  @override
  String get ai => 'AI';

  @override
  String get connection => 'Login';

  @override
  String get saleCreatedAction => 'Sale created';

  @override
  String get purchaseRecordedAction => 'Purchase recorded';

  @override
  String get paymentRecordedAction => 'Payment recorded';

  @override
  String get stockMovementAction => 'Stock movement';

  @override
  String get documentValidatedAction => 'Document validated';

  @override
  String get aiQueryAction => 'AI query';

  @override
  String get reportGeneratedAction => 'Report generated';

  @override
  String get noActionsRecorded => 'No actions recorded';

  @override
  String get noActionsOfThisType => 'No actions of this type';

  @override
  String get restrictedAccess => 'Restricted access';

  @override
  String get system => 'System';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get french => 'Français';

  @override
  String get days => 'days';

  @override
  String get search => 'Search';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get searchCustomers => 'Search by name, phone…';

  @override
  String get searchSuppliers => 'Search suppliers...';

  @override
  String get edit => 'Edit';

  @override
  String get editProduct => 'Edit product';

  @override
  String get deleteProduct => 'Delete product';

  @override
  String deleteConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteConfirmMessage => 'This action cannot be undone.';

  @override
  String get productInUse =>
      'This product cannot be deleted because it is used in sales, purchases or stock movements.';

  @override
  String get productDeleted => 'Product deleted';

  @override
  String get productUpdated => 'Product updated';

  @override
  String get currentStock => 'Current stock';

  @override
  String get inStock => 'in stock';

  @override
  String get details => 'Details';

  @override
  String get barcode => 'Barcode';

  @override
  String get noResults => 'No results';

  @override
  String get tryDifferentSearch => 'Try a different search term';

  @override
  String get customerDetails => 'Customer details';

  @override
  String get supplierDetails => 'Supplier details';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get editSupplier => 'Edit supplier';

  @override
  String get customerInUse =>
      'This customer cannot be deleted because they have sales history.';

  @override
  String get supplierInUse =>
      'This supplier cannot be deleted because they have purchase history.';

  @override
  String get customerDeleted => 'Customer deleted';

  @override
  String get customerUpdated => 'Customer updated';

  @override
  String get address => 'Address';

  @override
  String get totalPurchases => 'Total purchases';

  @override
  String get outstandingBalance => 'Outstanding balance';

  @override
  String get orders => 'Orders';

  @override
  String get lastOrder => 'Last order';

  @override
  String get never => 'Never';

  @override
  String daysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get today => 'Today';

  @override
  String get creditUsage => 'Credit usage';

  @override
  String get creditLimitExceeded => 'Credit limit exceeded';

  @override
  String get creditLimitNearlyReached => 'Credit limit nearly reached';

  @override
  String get purchaseHistory => 'Purchase history';

  @override
  String get noPurchaseHistory => 'No purchases yet';

  @override
  String get contact => 'Contact';

  @override
  String get callCustomer => 'Call';

  @override
  String get sendEmail => 'Email';

  @override
  String get paid => 'Paid';

  @override
  String get unpaid => 'Unpaid';

  @override
  String get taxId => 'Tax ID';

  @override
  String get contactPerson => 'Contact person';

  @override
  String get paymentTerms => 'Payment terms';

  @override
  String get paymentTermsCash => 'Cash';

  @override
  String paymentTermsDays(int days) {
    return '$days days';
  }

  @override
  String get bankAccount => 'Bank account (RIB)';

  @override
  String get notes => 'Notes';

  @override
  String get customerType => 'Customer type';

  @override
  String get individual => 'Individual';

  @override
  String get company => 'Company';

  @override
  String get supplierDeleted => 'Supplier deleted';

  @override
  String get supplierUpdated => 'Supplier updated';

  @override
  String get amountOwed => 'Amount owed';

  @override
  String get leadTime => 'Lead time';

  @override
  String get deliveryReliability => 'Delivery reliability';

  @override
  String get noDeliveryData => 'No delivery data yet';

  @override
  String onTimeDeliveries(int onTime, int total) {
    return '$onTime of $total on time';
  }

  @override
  String get reference => 'Reference';

  @override
  String get commercialInfo => 'Commercial information';

  @override
  String get totalOrders => 'Total orders';

  @override
  String get menu => 'Menu';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleFinance => 'Finance manager';

  @override
  String get roleStock => 'Stock manager';

  @override
  String get roleCommercial => 'Sales rep';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get roleAuditor => 'Auditor';

  @override
  String get business => 'Business';

  @override
  String get intelligence => 'Intelligence';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmMessage => 'You will need to sign in again.';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get thisMonth => 'This month';

  @override
  String get vsLastMonth => 'vs last month';

  @override
  String get noComparison => 'No comparison';

  @override
  String get stockValue => 'Stock value';

  @override
  String get salesThisMonth => 'Sales this month';

  @override
  String get revenueTrend => 'Revenue excl. VAT (last 30 days)';

  @override
  String get topProducts => 'Top products';

  @override
  String get noSalesYet => 'No sales recorded yet';

  @override
  String get alerts => 'Alerts';

  @override
  String get noAlerts => 'Nothing needs your attention';

  @override
  String get allGood => 'Everything looks good';

  @override
  String lowStockAlert(String name) {
    return '$name is out of stock';
  }

  @override
  String lowStockWarning(String name, int qty) {
    return '$name: only $qty left';
  }

  @override
  String creditExceededAlert(String name) {
    return '$name is over their credit limit';
  }

  @override
  String overduePaymentAlert(String name, int days) {
    return '$name: $days days overdue';
  }

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get noActivity => 'No activity yet';

  @override
  String get sale => 'Sale';

  @override
  String get purchase => 'Purchase';

  @override
  String get quickActions => 'Quick actions';

  @override
  String unitsSold(int qty) {
    return '$qty sold';
  }

  @override
  String get sku => 'Reference (SKU)';

  @override
  String get description => 'Description';

  @override
  String get category => 'Category';

  @override
  String get categories => 'Categories';

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryInUse =>
      'This category cannot be deleted because products are using it.';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get noCategories => 'No categories';

  @override
  String get noCategory => 'Uncategorized';

  @override
  String productCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: 'No products',
    );
    return '$_temp0';
  }

  @override
  String get color => 'Color';

  @override
  String get vatRate => 'VAT rate';

  @override
  String get maxThreshold => 'Max threshold';

  @override
  String get shelfLocation => 'Shelf location';

  @override
  String get defaultSupplier => 'Default supplier';

  @override
  String get saleUnit => 'Sale unit';

  @override
  String get purchaseUnit => 'Purchase unit';

  @override
  String get unitsPerPurchase => 'Units per purchase unit';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get productActive => 'Product is active';

  @override
  String get generalInfo => 'General information';

  @override
  String get pricingAndVat => 'Pricing & VAT';

  @override
  String get stockSettings => 'Stock settings';

  @override
  String get unitsAndPackaging => 'Units & packaging';

  @override
  String get productDetails => 'Product details';

  @override
  String get stockHistory => 'Stock history';

  @override
  String get noStockHistory => 'No stock movements yet';

  @override
  String get priceHt => 'Price (excl. VAT)';

  @override
  String get priceTtc => 'Price (incl. VAT)';

  @override
  String get marginAmount => 'Margin';

  @override
  String get filterByCategory => 'Filter by category';

  @override
  String get allCategories => 'All categories';

  @override
  String get showInactive => 'Show inactive';

  @override
  String get subtotalHt => 'Subtotal (excl. VAT)';

  @override
  String get totalVat => 'VAT';

  @override
  String get totalTtc => 'Total (incl. VAT)';

  @override
  String get dueDate => 'Due date';

  @override
  String get expectedDate => 'Expected delivery';

  @override
  String get receivedDate => 'Received on';

  @override
  String get markAsReceived => 'Mark as received';

  @override
  String get purchaseReceived => 'Purchase received';

  @override
  String get alreadyReceived => 'This purchase is already received';

  @override
  String get overdue => 'Overdue';

  @override
  String dueIn(int days) {
    return 'Due in $days days';
  }

  @override
  String get dueToday => 'Due today';

  @override
  String get pendingDelivery => 'Pending delivery';

  @override
  String get lineVat => 'VAT';

  @override
  String get invoiceDetails => 'Invoice details';

  @override
  String get optional => 'optional';

  @override
  String get searchSales => 'Search sales...';

  @override
  String get searchPurchases => 'Search purchases...';

  @override
  String get editSale => 'Edit sale';

  @override
  String get editPurchase => 'Edit purchase';

  @override
  String get saleHasPayments =>
      'This sale cannot be modified or cancelled because payments have been recorded against it.';

  @override
  String get purchaseHasPayments =>
      'This purchase cannot be modified or cancelled because payments have been recorded against it.';

  @override
  String get saleDeleted => 'Sale deleted';

  @override
  String get saleUpdated => 'Sale updated';

  @override
  String get purchaseDeleted => 'Purchase deleted';

  @override
  String get purchaseUpdated => 'Purchase updated';

  @override
  String get stockWillBeRestored => 'The stock will be restored.';

  @override
  String get searchWarehouses => 'Search warehouses...';

  @override
  String get newWarehouse => 'New warehouse';

  @override
  String get editWarehouse => 'Edit warehouse';

  @override
  String get warehouseInUse =>
      'This warehouse cannot be deleted because it has stock movements.';

  @override
  String get warehouseDeleted => 'Warehouse deleted';

  @override
  String get warehouseUpdated => 'Warehouse updated';

  @override
  String get code => 'Code';

  @override
  String get manager => 'Manager';

  @override
  String get totalUnits => 'Units in stock';

  @override
  String get distinctProducts => 'Products';

  @override
  String get warehouseActive => 'Warehouse is active';

  @override
  String get users => 'Users';

  @override
  String get user => 'User';

  @override
  String get newUser => 'New user';

  @override
  String get editUser => 'Edit user';

  @override
  String get searchUsers => 'Search users...';

  @override
  String get noUsers => 'No users';

  @override
  String get fullName => 'Full name';

  @override
  String get role => 'Role';

  @override
  String get newPassword => 'New password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get changePassword => 'Change password';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get passwordReset => 'Password reset';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get wrongPassword => 'Current password is incorrect';

  @override
  String get emailTaken => 'This email is already used';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get lastAdmin => 'You cannot remove the last administrator';

  @override
  String get cannotDeleteSelf => 'You cannot delete your own account';

  @override
  String get userHasActivity =>
      'This user cannot be deleted because they have activity in the system. Deactivate them instead.';

  @override
  String get userCreated => 'User created';

  @override
  String get userUpdated => 'User updated';

  @override
  String get userDeleted => 'User deleted';

  @override
  String get userActive => 'Account is active';

  @override
  String get neverLoggedIn => 'Never logged in';

  @override
  String get lastLogin => 'Last login';

  @override
  String get myProfile => 'My profile';

  @override
  String get accountSecurity => 'Account security';

  @override
  String get accessRights => 'Access rights';

  @override
  String permissionsCount(int count) {
    return '$count permissions';
  }

  @override
  String get accountDisabled =>
      'This account has been disabled. Contact your administrator.';

  @override
  String get forbidden => 'You do not have permission to do this';

  @override
  String get signUp => 'Create an account';

  @override
  String get signUpSubtitle => 'Set up your company on Forever One';

  @override
  String get noAccountYet => 'No account yet?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get backToLogin => 'Sign in';

  @override
  String get companyName => 'Company name';

  @override
  String get yourName => 'Your name';

  @override
  String get city => 'City';

  @override
  String get mainWarehouse => 'Main warehouse';

  @override
  String get createMyAccount => 'Create my account';

  @override
  String get accountCreated => 'Welcome to Forever One';

  @override
  String get registrationFailed => 'Registration failed, please try again';

  @override
  String get companyInfo => 'Your company';

  @override
  String get yourAccount => 'Your account';

  @override
  String get signUpDisclaimer =>
      'You will be the administrator of this company';

  @override
  String get searchCategories => 'Search categories...';

  @override
  String get partiallyPaid => 'Partially paid';

  @override
  String get exclVatShort => 'excl. VAT';

  @override
  String reasonOwes(String amount) {
    return 'Owes $amount';
  }

  @override
  String reasonNoPurchase(int days) {
    return 'No purchase for $days days';
  }

  @override
  String get reasonUpToDate => 'Up to date';

  @override
  String get followUpScore => 'Follow-up score';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String expectedOn(String date) {
    return 'Expected $date';
  }

  @override
  String receivedOn(String date) {
    return 'Received $date';
  }

  @override
  String unitsInStock(int count) {
    return '$count units in stock';
  }

  @override
  String get reasonNeverPurchased => 'No purchase recorded';

  @override
  String auditCreated(String entity) {
    return '$entity created';
  }

  @override
  String auditUpdated(String entity) {
    return '$entity updated';
  }

  @override
  String auditDeleted(String entity) {
    return '$entity deleted';
  }

  @override
  String get retry => 'Retry';

  @override
  String get aiNoKey =>
      'The AI assistant isn\'t configured yet. Ask your administrator to add the API key.';

  @override
  String get aiQuota =>
      'The AI assistant has reached its usage limit. Please try again later.';

  @override
  String get aiNetwork =>
      'Couldn\'t reach the AI assistant. Check the connection and try again.';

  @override
  String get aiBlocked => 'The assistant couldn\'t answer that question.';

  @override
  String get aiUnavailable => 'The AI assistant is temporarily unavailable.';

  @override
  String andOtherProducts(int count) {
    return 'and $count other products';
  }

  @override
  String get localData => 'Local data';

  @override
  String get back => 'Back';

  @override
  String get openMenu => 'Open menu';

  @override
  String get loading => 'Loading';

  @override
  String get collapseSidebar => 'Collapse sidebar';

  @override
  String get expandSidebar => 'Expand sidebar';

  @override
  String get serverUnreachable =>
      'Couldn\'t reach the server. Check your connection and try again.';

  @override
  String get loadFailedTitle => 'Couldn\'t load this page';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get close => 'Close';

  @override
  String get moreActions => 'More actions';

  @override
  String get send => 'Send';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get removeLine => 'Remove line';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get noNotifications => 'You\'re all caught up';

  @override
  String get noNotificationsHint =>
      'Stock, payment and delivery alerts will appear here.';

  @override
  String get notifOutOfStock => 'Out of stock';

  @override
  String get notifLowStock => 'Low stock';

  @override
  String get notifOverduePayments => 'Overdue customer payments';

  @override
  String get notifCreditExceeded => 'Credit limit exceeded';

  @override
  String get notifSupplierPaymentsDue => 'Supplier payments due';

  @override
  String get notifPendingDeliveries => 'Pending deliveries';

  @override
  String notifStockLeft(String count, String min) {
    return '$count left · minimum $min';
  }

  @override
  String notifDaysOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String notifDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days',
      one: 'Due tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get notifDueToday => 'Due today';

  @override
  String notifExpectedInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expected in $days days',
      one: 'Expected tomorrow',
      zero: 'Expected today',
    );
    return '$_temp0';
  }

  @override
  String notifDeliveryLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get notifNoDate => 'No delivery date';

  @override
  String notifOverLimit(String limit) {
    return 'Limit $limit';
  }

  @override
  String alertsBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alerts',
      one: '1 alert',
    );
    return '$_temp0';
  }

  @override
  String alertsOutOfStock(int count) {
    return '$count out of stock';
  }

  @override
  String alertsLowStock(int count) {
    return '$count low stock';
  }

  @override
  String alertsOverdue(int count) {
    return '$count overdue payments';
  }

  @override
  String alertsOther(int count) {
    return '$count other';
  }

  @override
  String get tabHome => 'Home';

  @override
  String get tabCopilot => 'Copilot';

  @override
  String get addProduct => 'Add product';

  @override
  String get scanShort => 'Scan';

  @override
  String get seeAll => 'See all';

  @override
  String get revenueThisMonth => 'Revenue excl. VAT this month';

  @override
  String get downloadPdfReport => 'Download PDF report';

  @override
  String get colVat => 'VAT';

  @override
  String get colMargin => 'Margin';

  @override
  String get colBalance => 'Balance';

  @override
  String get colProducts => 'Products';

  @override
  String get colPriceInclVat => 'Price incl. VAT';

  @override
  String get colTotalInclVat => 'Total incl. VAT';

  @override
  String get colSku => 'SKU';

  @override
  String get statusOutOfStock => 'Out of stock';

  @override
  String get statusLowStock => 'Low stock';

  @override
  String get statusUpToDate => 'Up to date';

  @override
  String get statusOverLimit => 'Over limit';

  @override
  String get statusToPay => 'To pay';

  @override
  String get statusPendingDelivery => 'Pending delivery';

  @override
  String get statusNoBalance => 'Settled';

  @override
  String get statusLateDelivery => 'Late delivery';

  @override
  String get requiredField => 'Required';

  @override
  String get lines => 'Lines';

  @override
  String get qtyShort => 'Qty';

  @override
  String get removeLineTooltip => 'Remove line';

  @override
  String get minimum => 'Min.';

  @override
  String get suggestedOrder => 'To order';

  @override
  String get lastSale => 'Last sale';

  @override
  String get score => 'Score';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get errNetwork => 'Couldn\'t reach the server. Check your connection.';

  @override
  String get errLoadFailed => 'Couldn\'t load the data.';

  @override
  String get errSaveFailed => 'Couldn\'t save the changes.';

  @override
  String get errDeleteFailed => 'Couldn\'t delete this item.';

  @override
  String get errInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errLoginFailed => 'Sign-in failed. Please try again.';

  @override
  String get errSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get errMissingFields => 'Some required information is missing.';

  @override
  String errFieldRequired(String field) {
    return '$field is required.';
  }

  @override
  String get errNameRequired => 'A name is required.';

  @override
  String get errLinesRequired => 'Add at least one line.';

  @override
  String get errNotFound => 'This item no longer exists.';

  @override
  String get errInvalidRole => 'This role is not valid.';

  @override
  String get errInvalidPaymentTarget =>
      'A payment must be for a sale or a purchase, not both.';

  @override
  String get errNoImage => 'No image was received.';

  @override
  String get errUploadFailed => 'The image could not be saved.';

  @override
  String get purchaseAlreadyReceived =>
      'This purchase has already been received.';

  @override
  String get reportReady => 'Report downloaded';

  @override
  String get reportFailed => 'Couldn\'t generate the report. Please try again.';

  @override
  String get auditSignedIn => 'Signed in';

  @override
  String get auditProfileUpdated => 'Profile updated';

  @override
  String tableResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String tableRange(int from, int to, int total) {
    return '$from–$to of $total';
  }

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get filterAll => 'All';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLast30Days => 'Last 30 days';

  @override
  String get periodAll => 'All time';

  @override
  String get statusReorderSoon => 'Reorder soon';

  @override
  String get activeFilter => 'Active';

  @override
  String get navGroupSales => 'Sales';

  @override
  String get navGroupPurchasing => 'Purchasing';

  @override
  String get navGroupInventory => 'Inventory';

  @override
  String get navGroupIntelligence => 'Intelligence';

  @override
  String get navGroupAdmin => 'Administration';

  @override
  String get askAi => 'Ask AI';

  @override
  String get openProfile => 'Open my profile';

  @override
  String get statInvoiced => 'Invoiced · incl. VAT';

  @override
  String get statPurchased => 'Purchased';

  @override
  String get toCollect => 'To collect · incl. VAT';

  @override
  String issuedOn(String date) {
    return 'Issued $date';
  }

  @override
  String get period7d => '7D';

  @override
  String get period30d => '30D';

  @override
  String get period90d => '90D';

  @override
  String get period12m => '12M';

  @override
  String get chartPeriod => 'Chart period';

  @override
  String get thisPeriod => 'This period';

  @override
  String get previousPeriod => 'Previous period';

  @override
  String get netPosition => 'Net position · incl. VAT';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get allClear => 'Nothing needs your attention.';

  @override
  String get noSalesInPeriod => 'No sales in this period';

  @override
  String get chartLoadFailed => 'Couldn\'t load this period.';

  @override
  String overdueInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue invoices',
      one: '1 overdue invoice',
      zero: 'No overdue invoice',
    );
    return '$_temp0';
  }

  @override
  String lowStockProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products to reorder',
      one: '1 product to reorder',
      zero: 'All products in stock',
    );
    return '$_temp0';
  }

  @override
  String revenueTrendLabel(String amount) {
    return 'Revenue excl. VAT trend, $amount in this period';
  }

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get cashPosition => 'Cash position';

  @override
  String get moreShort => 'More';

  @override
  String get toReorder => 'To reorder';

  @override
  String get lowOrOutOfStock => 'Low or out of stock';

  @override
  String get tabStock => 'Stock';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get earlier => 'Earlier';

  @override
  String get thisWeek => 'This week';

  @override
  String get sortBy => 'Sort by';

  @override
  String get callAction => 'Call';

  @override
  String get emailAction => 'Email';

  @override
  String get messageAction => 'Message';

  @override
  String stockLeft(String count) {
    return '$count left';
  }

  @override
  String get owesYouMost => 'Owe you the most';

  @override
  String get oldestSupplierBills => 'Oldest supplier bills';

  @override
  String get suppliersToPayFirst => 'Suppliers to pay first';

  @override
  String get reportTypeDirector => 'Director report';

  @override
  String auditEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String auditEntriesFiltered(int shown, int total) {
    return '$shown of $total entries';
  }

  @override
  String get statusInStock => 'In stock';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get scanCode => 'Scan a code';

  @override
  String get emailAddress => 'Email address';

  @override
  String get cityHint => 'e.g. Sfax';

  @override
  String get phoneHint => 'e.g. 74 123 456';

  @override
  String get emailHint => 'e.g. name@company.tn';

  @override
  String get viewAll => 'View all';

  @override
  String get copilot => 'Copilot';

  @override
  String get productsAndCategories => 'Products & categories';

  @override
  String get notifLateDeliveries => 'Late deliveries';

  @override
  String get pdfReport => 'PDF report';

  @override
  String notifExpectedLate(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
    );
    return 'expected $date, $_temp0';
  }

  @override
  String overduePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue payments',
      one: '1 overdue payment',
      zero: 'No overdue payment',
    );
    return '$_temp0';
  }

  @override
  String get sortNewestFirst => 'newest first';

  @override
  String get sortOldestFirst => 'oldest first';

  @override
  String reasonOwesOverdue(String amount, String overdue, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
    );
    return 'Owes $amount · $overdue overdue, $_temp0';
  }

  @override
  String reasonOwesNotDue(String amount) {
    return 'Owes $amount · not due yet';
  }

  @override
  String get alreadyCancelled => 'This document is already cancelled.';

  @override
  String get cancelSale => 'Cancel sale';

  @override
  String cancelSaleTitle(String number) {
    return 'Cancel $number?';
  }

  @override
  String get cancelSaleMessage =>
      'The invoice stays on record with its number and is marked Cancelled. A credit note is issued and the stock comes back.';

  @override
  String get cancelReasonLabel => 'Reason (required)';

  @override
  String get cancelReasonRequired => 'Enter a reason';

  @override
  String get keepSale => 'Keep the sale';

  @override
  String saleCancelled(String number) {
    return 'Sale cancelled · credit note $number';
  }

  @override
  String get creditNote => 'Credit note';

  @override
  String get cancelReason => 'Reason';

  @override
  String get cancelPurchase => 'Cancel purchase';

  @override
  String cancelPurchaseTitle(String number) {
    return 'Cancel $number?';
  }

  @override
  String get cancelPurchaseMessage =>
      'The order stays on record with its number and is marked Cancelled. Goods already received leave the stock again.';

  @override
  String get keepPurchase => 'Keep the purchase';

  @override
  String get purchaseCancelled => 'Purchase cancelled';

  @override
  String get movementReturn => 'Return';

  @override
  String get toCollectShort => 'To collect';

  @override
  String get inclVat => 'incl. VAT';

  @override
  String movementReturnNote(String number) {
    return 'Return · $number cancelled';
  }

  @override
  String get saleCancelledAction => 'Sale cancelled';

  @override
  String get sortOldestSaleFirst => 'Oldest sale first';

  @override
  String get sortNewestSaleFirst => 'Most recent sale first';

  @override
  String get sortHighestFirst => 'highest first';

  @override
  String get sortLowestFirst => 'lowest first';

  @override
  String get sortAZ => 'A → Z';

  @override
  String get sortZA => 'Z → A';

  @override
  String salesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
    );
    return '$_temp0';
  }

  @override
  String customersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
    );
    return '$_temp0';
  }

  @override
  String purchasesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count purchases',
      one: '1 purchase',
    );
    return '$_temp0';
  }

  @override
  String suppliersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suppliers',
      one: '1 supplier',
    );
    return '$_temp0';
  }

  @override
  String warehousesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warehouses',
      one: '1 warehouse',
    );
    return '$_temp0';
  }

  @override
  String usersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count users',
      one: '1 user',
    );
    return '$_temp0';
  }

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String overdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Overdue · $days days',
      one: 'Overdue · 1 day',
      zero: 'Overdue',
    );
    return '$_temp0';
  }

  @override
  String get totalAmount => 'Total amount';

  @override
  String get lineItems => 'Line items';

  @override
  String get change => 'Change';

  @override
  String get selectCustomer => 'Select a customer';

  @override
  String get selectWarehouse => 'Select a warehouse';

  @override
  String get selectProduct => 'Select a product';

  @override
  String get addAction => 'Add';

  @override
  String customerOwes(String amount) {
    return 'Owes $amount';
  }

  @override
  String customerLimit(String amount) {
    return 'limit $amount';
  }

  @override
  String get nothingOwed => 'Nothing owed';

  @override
  String inStockN(int count) {
    return '$count in stock';
  }

  @override
  String onlyNInStock(int count) {
    return 'Only $count in stock';
  }

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get chooseAction => 'Choose';

  @override
  String get searchByNameOrCode => 'Search name or code';

  @override
  String get productCode => 'Product code';

  @override
  String minimumN(int count) {
    return 'Minimum $count';
  }

  @override
  String unitsOf(String unit, int count) {
    return '$unit of $count';
  }

  @override
  String get selectWarehouse2 => 'Select a warehouse';

  @override
  String get enterQuantity => 'Enter quantity';

  @override
  String get reasonNotes => 'Reason / notes';

  @override
  String get reasonHint => 'Add any reference numbers or reasons…';

  @override
  String get hintProductName => 'Product name';

  @override
  String get hintDescription => 'Optional description';

  @override
  String get hintSaleUnit => 'e.g. piece, bottle, kg';

  @override
  String get hintPurchaseUnit => 'e.g. carton, pack, bag';

  @override
  String get hintUnitsPer => 'e.g. 12';

  @override
  String get hintShelf => 'e.g. Shelf A3';

  @override
  String get hintNotes => 'Additional notes…';

  @override
  String get noSupplier => 'No supplier';

  @override
  String get hintCategoryName => 'e.g. Canned food';

  @override
  String get hintWarehouseName => 'e.g. Main store';

  @override
  String get hintWarehouseCode => 'e.g. WH-02';

  @override
  String get hintLocation => 'e.g. Sfax, Route de Tunis';

  @override
  String get hintAddress => 'Street, city';

  @override
  String get hintManager => 'Manager name';

  @override
  String get hintPhone => 'e.g. 20 123 456';

  @override
  String amountOfLimit(String amount, String limit) {
    return '$amount of $limit';
  }

  @override
  String get purchasesPerMonth => 'Purchases per month';

  @override
  String get recentInvoices => 'Recent invoices';

  @override
  String get hintBusinessName => 'Business or person name';

  @override
  String get hintEmail => 'name@company.tn';

  @override
  String get selectSupplier => 'Select a supplier';

  @override
  String get delivery => 'Delivery';

  @override
  String get hintSupplierName => 'Company name';

  @override
  String get hintContactPerson => 'Contact person';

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
    return 'to order $value';
  }

  @override
  String get scanTipFlat => 'Place the invoice on a flat surface';

  @override
  String get scanTipLight => 'Use good lighting';

  @override
  String get scanTipTotal => 'Make sure the total is visible';

  @override
  String get scanAnother => 'Scan another';

  @override
  String get dateFormatHint => 'dd/mm/yyyy';

  @override
  String get hintFullName => 'First and last name';

  @override
  String get hintPasswordMin => '8 characters minimum';

  @override
  String get sortAndFilter => 'Sort and filter';

  @override
  String get resetFilters => 'Reset';

  @override
  String showResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count results',
      one: 'Show 1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get scanProductTitle => 'Scan a product';

  @override
  String get scanProductHint => 'Point the camera at the product\'s barcode';

  @override
  String get cameraDenied =>
      'Camera access is off. Allow it in the phone settings to scan barcodes.';

  @override
  String get cameraUnavailable => 'The camera can\'t be opened on this device.';

  @override
  String get flashlight => 'Flashlight';

  @override
  String noProductForCode(String code) {
    return 'No product has the code $code.';
  }

  @override
  String revenueLastDays(int days) {
    return 'Revenue excl. VAT · last $days days';
  }

  @override
  String get revenueLast12Months => 'Revenue excl. VAT · last 12 months';

  @override
  String vsPreviousDays(int days) {
    return 'vs previous $days days';
  }

  @override
  String get vsPrevious12Months => 'vs previous 12 months';

  @override
  String productSavedWithCode(String code) {
    return 'Product saved · code $code';
  }

  @override
  String get productCodeAutoHint => 'Automatic if left empty';

  @override
  String get skuTaken =>
      'This product code is already used by another product.';

  @override
  String saleCreatedNumber(String number, String total) {
    return 'Sale $number created · Total $total DT';
  }

  @override
  String purchaseRecordedNumber(String number, String total) {
    return 'Purchase $number recorded · Total $total DT';
  }

  @override
  String get inclVatShort => 'incl. VAT';

  @override
  String get rowActionsHint => 'Press and hold a row for more actions';

  @override
  String get recentMovements => 'Recent movements';

  @override
  String get reportPreparing =>
      'Preparing your PDF report… this can take about 15 seconds';

  @override
  String get movementFromSale => 'Sale';

  @override
  String get movementFromPurchase => 'Purchase';

  @override
  String get logoutConfirmAction => 'Log out';

  @override
  String get editProfile => 'Edit profile';

  @override
  String notifInvoicesOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices overdue',
      one: '1 invoice overdue',
    );
    return '$_temp0';
  }

  @override
  String get leavePageTitle => 'Leave this page?';

  @override
  String get leavePageBody => 'What you typed will be lost.';

  @override
  String get leavePage => 'Leave';

  @override
  String get pagePrevious => 'Previous';

  @override
  String get pageNext => 'Next';

  @override
  String get openInvoice => 'Open invoice';

  @override
  String get colType => 'Type';

  @override
  String get colSource => 'Source';

  @override
  String get openProduct => 'Open product';

  @override
  String get purchaseDetails => 'Purchase details';

  @override
  String get openCustomer => 'Open customer';

  @override
  String get openSupplier => 'Open supplier';

  @override
  String get colCoverage => 'Days of coverage';

  @override
  String get colDailySales => 'Daily sales';

  @override
  String perDayRate(Object value) {
    return '$value/day';
  }

  @override
  String get colAction => 'Action';

  @override
  String get colDetails => 'Details';

  @override
  String get colDateTime => 'Date and time';

  @override
  String get colInvoice => 'Invoice';

  @override
  String get colOrder => 'Order';

  @override
  String alertsOverdueCustomers(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue customers',
      one: '1 overdue customer',
    );
    return '$_temp0';
  }

  @override
  String alertsLateDeliveries(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late deliveries',
      one: '1 late delivery',
    );
    return '$_temp0';
  }

  @override
  String alertsOverLimit(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers over credit limit',
      one: '1 customer over credit limit',
    );
    return '$_temp0';
  }

  @override
  String alertsSupplierBills(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count supplier bills due',
      one: '1 supplier bill due',
    );
    return '$_temp0';
  }

  @override
  String alertsExpectedDeliveries(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deliveries expected',
      one: '1 delivery expected',
    );
    return '$_temp0';
  }

  @override
  String get noAccessTitle => 'You don\'t have access to this page';

  @override
  String get noAccessBody =>
      'Your role doesn\'t include this page. If you need it, ask an administrator.';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get tabMovements => 'Movements';

  @override
  String get correctAction => 'Correct';

  @override
  String correctSaleTitle(String number) {
    return 'Correct $number?';
  }

  @override
  String get correctSaleMessage =>
      'A confirmed invoice can\'t be changed. Correct cancels it (credit note, stock comes back) and opens a new sale with the same lines. Fix them and confirm: the new invoice gets the next number.';

  @override
  String correctPurchaseTitle(String number) {
    return 'Correct $number?';
  }

  @override
  String get correctPurchaseMessage =>
      'A received purchase can\'t be changed. Correct cancels it (its stock leaves again) and opens a new purchase with the same lines. Fix them and confirm: the new order gets the next number.';

  @override
  String correctingSaleBanner(String number, String creditNote) {
    return '$number is cancelled (credit note $creditNote). Fix the lines below and confirm the new invoice.';
  }

  @override
  String correctingPurchaseBanner(String number) {
    return '$number is cancelled. Fix the lines below and confirm the new purchase.';
  }

  @override
  String correctsNote(String number) {
    return 'Corrects $number';
  }

  @override
  String get correctSaleTopTitle => 'Corrected sale';

  @override
  String get correctPurchaseTopTitle => 'Corrected purchase';

  @override
  String get editNotes => 'Edit notes';

  @override
  String get noNotes => 'No notes';

  @override
  String get notesSaved => 'Notes saved';

  @override
  String get creditNotePdf => 'Credit note (PDF)';

  @override
  String get creditNotePreparing => 'Preparing the credit note…';

  @override
  String get creditNoteReady => 'Credit note ready';

  @override
  String get creditNoteFailed =>
      'The credit note couldn\'t be downloaded. Try again.';

  @override
  String get saleLocked =>
      'A confirmed invoice can\'t be changed. Use Correct to cancel it and issue a new one.';

  @override
  String get purchaseLocked =>
      'A received purchase can\'t be changed. Use Correct to cancel it and enter a new one.';

  @override
  String get stampDuty => 'Stamp duty (timbre fiscal)';

  @override
  String get docOpen => 'Open';

  @override
  String get docDownload => 'Download';

  @override
  String get docShare => 'Share';

  @override
  String get invoiceDocument => 'Invoice';

  @override
  String get invoicePdf => 'Invoice (PDF)';

  @override
  String get invoicePreparing => 'Preparing the invoice…';

  @override
  String get invoiceReady => 'Invoice ready';

  @override
  String get invoiceFailed => 'The invoice couldn\'t be downloaded. Try again.';

  @override
  String documentSaved(String filename) {
    return '$filename saved';
  }

  @override
  String shareInvoiceText(String number) {
    return 'Invoice $number';
  }

  @override
  String shareCreditNoteText(String number, String invoice) {
    return 'Credit note $number for invoice $invoice';
  }

  @override
  String get companySettings => 'Company';

  @override
  String get companySubtitle => 'Printed on your invoices';

  @override
  String get companyHelp =>
      'These details are printed at the top of every invoice and credit note.';

  @override
  String get companyIdentity => 'Name and contact';

  @override
  String get companyLegal => 'Legal identifiers';

  @override
  String get companyNameRequired => 'Enter the company name';

  @override
  String get taxIdMf => 'Tax ID (matricule fiscal)';

  @override
  String get tradeRegister => 'Trade register (RC)';

  @override
  String get companySaved => 'Company details saved';

  @override
  String get discardSaleTitle => 'Discard this sale?';

  @override
  String get discardPurchaseTitle => 'Discard this purchase?';

  @override
  String get discardPaymentTitle => 'Discard this payment?';

  @override
  String get discardMovementTitle => 'Discard this movement?';

  @override
  String get discardChangesTitle => 'Discard your changes?';

  @override
  String get discardBody => 'What you entered will be lost.';

  @override
  String get discardCorrectionBody =>
      'What you entered will be lost, and the cancelled invoice stays cancelled with no replacement.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discardAction => 'Discard';

  @override
  String stampDutySwitchHint(String amount) {
    return '$amount · on for companies, off for individuals by default';
  }

  @override
  String get awaitingDelivery => 'Awaiting delivery';

  @override
  String awaitingDeliveryLate(int count, int late) {
    return '$count · $late late';
  }

  @override
  String get errInvalidQuantity => 'Enter a whole quantity of 1 or more.';

  @override
  String get errInvalidAmount => 'This amount isn\'t valid.';

  @override
  String get errInvalidNumber => 'One of the numbers isn\'t valid.';

  @override
  String get errInvalidDate => 'This date isn\'t valid.';

  @override
  String get errTextTooLong => 'This text is too long.';

  @override
  String get errInsufficientStock => 'Not enough in stock in this warehouse.';

  @override
  String get errAmountAboveBalance => 'This is more than what is left to pay.';

  @override
  String get errInvalidImage => 'This file isn\'t a photo the app can read.';

  @override
  String get errServer => 'The server had a problem. Please try again.';

  @override
  String get dormantOne => 'Dormant';

  @override
  String labelValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get fromWarehouse => 'From warehouse';

  @override
  String get toWarehouse => 'To warehouse';

  @override
  String inThisWarehouse(int count) {
    return '$count in this warehouse';
  }

  @override
  String onlyInThisWarehouse(int count) {
    return 'Only $count in this warehouse';
  }

  @override
  String get countedQuantity => 'Counted quantity';

  @override
  String get correctionCounted => 'Counted';

  @override
  String get correctionAdd => '+ Add';

  @override
  String get correctionRemove => '− Remove';

  @override
  String correctionPreview(int before, int after, String change) {
    return 'Stock here: $before → $after ($change)';
  }

  @override
  String get correctionNoChange => 'Same as the stock: nothing to correct.';

  @override
  String get correctionReasonHint => 'e.g. stock count, damaged, lost';

  @override
  String transferTo(String warehouse) {
    return 'Transfer to $warehouse';
  }

  @override
  String transferFrom(String warehouse) {
    return 'Transfer from $warehouse';
  }

  @override
  String transferRecorded(String from, String to, int left, int arrived) {
    return 'Transferred · $from: $left · $to: $arrived';
  }

  @override
  String get needTwoWarehouses => 'Add a second warehouse to transfer stock.';

  @override
  String get errSameWarehouse => 'Choose two different warehouses.';

  @override
  String get stockTransferAction => 'Stock transfer';

  @override
  String get stockCorrectionAction => 'Stock correction';

  @override
  String get purchaseStockUsed =>
      'This purchase can\'t be cancelled: some of its goods were already sold or moved, so the stock would go below zero.';
}

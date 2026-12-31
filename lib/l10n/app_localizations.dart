import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Forever One'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'AI operating system for small businesses'**
  String get appTagline;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Access your management space'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @copyright.
  ///
  /// In en, this message translates to:
  /// **'ForeverSoftware © 2026'**
  String get copyright;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {email}'**
  String welcome(String email);

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue excl. VAT'**
  String get revenue;

  /// No description provided for @receivables.
  ///
  /// In en, this message translates to:
  /// **'Receivables'**
  String get receivables;

  /// No description provided for @payables.
  ///
  /// In en, this message translates to:
  /// **'Payables'**
  String get payables;

  /// No description provided for @lowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low stock alerts'**
  String get lowStockAlerts;

  /// No description provided for @management.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get management;

  /// No description provided for @aiCopilot.
  ///
  /// In en, this message translates to:
  /// **'AI Copilot'**
  String get aiCopilot;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @generatePdfReport.
  ///
  /// In en, this message translates to:
  /// **'Generate PDF report'**
  String get generatePdfReport;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @warehouses.
  ///
  /// In en, this message translates to:
  /// **'Warehouses'**
  String get warehouses;

  /// No description provided for @movements.
  ///
  /// In en, this message translates to:
  /// **'Stock movements'**
  String get movements;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @suppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliers;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchases;

  /// No description provided for @scanner.
  ///
  /// In en, this message translates to:
  /// **'Scanner'**
  String get scanner;

  /// No description provided for @audit.
  ///
  /// In en, this message translates to:
  /// **'Audit'**
  String get audit;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @minThreshold.
  ///
  /// In en, this message translates to:
  /// **'Min threshold'**
  String get minThreshold;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @creditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get creditLimit;

  /// No description provided for @leadTimeDays.
  ///
  /// In en, this message translates to:
  /// **'Lead time (days)'**
  String get leadTimeDays;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @newProduct.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProduct;

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get newCustomer;

  /// No description provided for @newSupplier.
  ///
  /// In en, this message translates to:
  /// **'New supplier'**
  String get newSupplier;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get newSale;

  /// No description provided for @newPurchase.
  ///
  /// In en, this message translates to:
  /// **'New purchase'**
  String get newPurchase;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @warehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get warehouse;

  /// No description provided for @threshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold'**
  String get threshold;

  /// No description provided for @margin.
  ///
  /// In en, this message translates to:
  /// **'margin'**
  String get margin;

  /// No description provided for @creditLimitShort.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get creditLimitShort;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products'**
  String get noProducts;

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers'**
  String get noCustomers;

  /// No description provided for @noSuppliers.
  ///
  /// In en, this message translates to:
  /// **'No suppliers'**
  String get noSuppliers;

  /// No description provided for @noSales.
  ///
  /// In en, this message translates to:
  /// **'No sales'**
  String get noSales;

  /// No description provided for @noPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases'**
  String get noPurchases;

  /// No description provided for @noWarehouses.
  ///
  /// In en, this message translates to:
  /// **'No warehouses'**
  String get noWarehouses;

  /// No description provided for @tapPlusToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add one'**
  String get tapPlusToAdd;

  /// No description provided for @tapPlusToCreate.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create one'**
  String get tapPlusToCreate;

  /// No description provided for @tapPlusToRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap + to record one'**
  String get tapPlusToRecord;

  /// No description provided for @addProductLine.
  ///
  /// In en, this message translates to:
  /// **'Add a product'**
  String get addProductLine;

  /// No description provided for @noLines.
  ///
  /// In en, this message translates to:
  /// **'No lines'**
  String get noLines;

  /// No description provided for @linesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String linesCount(int count);

  /// No description provided for @addAtLeastOneProduct.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product'**
  String get addAtLeastOneProduct;

  /// No description provided for @unitCost.
  ///
  /// In en, this message translates to:
  /// **'Unit cost'**
  String get unitCost;

  /// No description provided for @confirmSale.
  ///
  /// In en, this message translates to:
  /// **'Confirm sale'**
  String get confirmSale;

  /// No description provided for @confirmPurchase.
  ///
  /// In en, this message translates to:
  /// **'Confirm purchase'**
  String get confirmPurchase;

  /// No description provided for @saleCreated.
  ///
  /// In en, this message translates to:
  /// **'Sale created · Total {total} DT'**
  String saleCreated(String total);

  /// No description provided for @purchaseRecorded.
  ///
  /// In en, this message translates to:
  /// **'Purchase recorded · Total {total} DT'**
  String purchaseRecorded(String total);

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @movementType.
  ///
  /// In en, this message translates to:
  /// **'Movement type'**
  String get movementType;

  /// No description provided for @stockIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get stockIn;

  /// No description provided for @stockOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get stockOut;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @correction.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get correction;

  /// No description provided for @recordMovement.
  ///
  /// In en, this message translates to:
  /// **'Record movement'**
  String get recordMovement;

  /// No description provided for @stockMovement.
  ///
  /// In en, this message translates to:
  /// **'Stock movement'**
  String get stockMovement;

  /// No description provided for @movementRecorded.
  ///
  /// In en, this message translates to:
  /// **'Movement recorded · Current stock: {stock}'**
  String movementRecorded(int stock);

  /// No description provided for @currentStockAfter.
  ///
  /// In en, this message translates to:
  /// **'Current stock after movement: {stock}'**
  String currentStockAfter(int stock);

  /// No description provided for @paidInFull.
  ///
  /// In en, this message translates to:
  /// **'Fully paid'**
  String get paidInFull;

  /// No description provided for @balanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get balanceDue;

  /// No description provided for @alreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'Already paid'**
  String get alreadyPaid;

  /// No description provided for @remainingDue.
  ///
  /// In en, this message translates to:
  /// **'Remaining due'**
  String get remainingDue;

  /// No description provided for @percentSettled.
  ///
  /// In en, this message translates to:
  /// **'{percent} % settled'**
  String percentSettled(String percent);

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @payFullAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay full amount'**
  String get payFullAmount;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @bankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get bankTransfer;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @recordThePayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordThePayment;

  /// No description provided for @scanDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan a document'**
  String get scanDocument;

  /// No description provided for @photographInvoice.
  ///
  /// In en, this message translates to:
  /// **'Photograph an invoice'**
  String get photographInvoice;

  /// No description provided for @amountsExtractedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Amounts will be extracted automatically'**
  String get amountsExtractedAutomatically;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @analyzingDocument.
  ///
  /// In en, this message translates to:
  /// **'Analyzing document...'**
  String get analyzingDocument;

  /// No description provided for @extractionReliable.
  ///
  /// In en, this message translates to:
  /// **'Reliable extraction'**
  String get extractionReliable;

  /// No description provided for @verificationAdvised.
  ///
  /// In en, this message translates to:
  /// **'Verification advised'**
  String get verificationAdvised;

  /// No description provided for @verificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Verification required'**
  String get verificationRequired;

  /// No description provided for @extractionConfidence.
  ///
  /// In en, this message translates to:
  /// **'Extraction confidence: {confidence} %'**
  String extractionConfidence(int confidence);

  /// No description provided for @checkAndCorrect.
  ///
  /// In en, this message translates to:
  /// **'Check and correct if needed'**
  String get checkAndCorrect;

  /// No description provided for @validateAndSave.
  ///
  /// In en, this message translates to:
  /// **'Validate and save'**
  String get validateAndSave;

  /// No description provided for @rawExtractedText.
  ///
  /// In en, this message translates to:
  /// **'Raw extracted text'**
  String get rawExtractedText;

  /// No description provided for @noTextDetected.
  ///
  /// In en, this message translates to:
  /// **'(no text detected)'**
  String get noTextDetected;

  /// No description provided for @documentValidated.
  ///
  /// In en, this message translates to:
  /// **'Document validated and saved'**
  String get documentValidated;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'Business assistant'**
  String get aiAssistant;

  /// No description provided for @askYourBusiness.
  ///
  /// In en, this message translates to:
  /// **'Ask your business'**
  String get askYourBusiness;

  /// No description provided for @askQuestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a question about your sales, stock or customers'**
  String get askQuestionSubtitle;

  /// No description provided for @askYourQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask your question...'**
  String get askYourQuestion;

  /// No description provided for @analyzingData.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get analyzingData;

  /// No description provided for @suggestStockRupture.
  ///
  /// In en, this message translates to:
  /// **'Which products risk running out?'**
  String get suggestStockRupture;

  /// No description provided for @suggestCustomerDebts.
  ///
  /// In en, this message translates to:
  /// **'Which customers owe me money?'**
  String get suggestCustomerDebts;

  /// No description provided for @suggestActivitySummary.
  ///
  /// In en, this message translates to:
  /// **'Give me a summary of my activity'**
  String get suggestActivitySummary;

  /// No description provided for @insightsAndForecasts.
  ///
  /// In en, this message translates to:
  /// **'Insights & forecasts'**
  String get insightsAndForecasts;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @dormant.
  ///
  /// In en, this message translates to:
  /// **'Dormant'**
  String get dormant;

  /// No description provided for @followUps.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups'**
  String get followUps;

  /// No description provided for @noStockData.
  ///
  /// In en, this message translates to:
  /// **'No stock data'**
  String get noStockData;

  /// No description provided for @addProductsForForecasts.
  ///
  /// In en, this message translates to:
  /// **'Add products to see forecasts'**
  String get addProductsForForecasts;

  /// No description provided for @daysOfCoverage.
  ///
  /// In en, this message translates to:
  /// **'{days} days of coverage · {rate}/day'**
  String daysOfCoverage(int days, String rate);

  /// No description provided for @noRecentSales.
  ///
  /// In en, this message translates to:
  /// **'No recent sales'**
  String get noRecentSales;

  /// No description provided for @orderUnits.
  ///
  /// In en, this message translates to:
  /// **'Order {units} units'**
  String orderUnits(int units);

  /// No description provided for @rupture.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get rupture;

  /// No description provided for @soon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get soon;

  /// No description provided for @noDormantProducts.
  ///
  /// In en, this message translates to:
  /// **'No dormant products'**
  String get noDormantProducts;

  /// No description provided for @allProductsSelling.
  ///
  /// In en, this message translates to:
  /// **'All your products are selling regularly'**
  String get allProductsSelling;

  /// No description provided for @neverSold.
  ///
  /// In en, this message translates to:
  /// **'Never sold'**
  String get neverSold;

  /// No description provided for @lastSaleDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Last sale {days} days ago'**
  String lastSaleDaysAgo(int days);

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers'**
  String get noCustomersYet;

  /// No description provided for @addCustomersForScores.
  ///
  /// In en, this message translates to:
  /// **'Add customers to see scores'**
  String get addCustomersForScores;

  /// No description provided for @auditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get auditLog;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @logins.
  ///
  /// In en, this message translates to:
  /// **'Logins'**
  String get logins;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @ai.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ai;

  /// No description provided for @connection.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get connection;

  /// No description provided for @saleCreatedAction.
  ///
  /// In en, this message translates to:
  /// **'Sale created'**
  String get saleCreatedAction;

  /// No description provided for @purchaseRecordedAction.
  ///
  /// In en, this message translates to:
  /// **'Purchase recorded'**
  String get purchaseRecordedAction;

  /// No description provided for @paymentRecordedAction.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get paymentRecordedAction;

  /// No description provided for @stockMovementAction.
  ///
  /// In en, this message translates to:
  /// **'Stock movement'**
  String get stockMovementAction;

  /// No description provided for @documentValidatedAction.
  ///
  /// In en, this message translates to:
  /// **'Document validated'**
  String get documentValidatedAction;

  /// No description provided for @aiQueryAction.
  ///
  /// In en, this message translates to:
  /// **'AI query'**
  String get aiQueryAction;

  /// No description provided for @reportGeneratedAction.
  ///
  /// In en, this message translates to:
  /// **'Report generated'**
  String get reportGeneratedAction;

  /// No description provided for @noActionsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No actions recorded'**
  String get noActionsRecorded;

  /// No description provided for @noActionsOfThisType.
  ///
  /// In en, this message translates to:
  /// **'No actions of this type'**
  String get noActionsOfThisType;

  /// No description provided for @restrictedAccess.
  ///
  /// In en, this message translates to:
  /// **'Restricted access'**
  String get restrictedAccess;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProducts;

  /// No description provided for @searchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search by name, phone…'**
  String get searchCustomers;

  /// No description provided for @searchSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Search suppliers...'**
  String get searchSuppliers;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @deleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get deleteProduct;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteConfirmTitle(String name);

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get deleteConfirmMessage;

  /// No description provided for @productInUse.
  ///
  /// In en, this message translates to:
  /// **'This product cannot be deleted because it is used in sales, purchases or stock movements.'**
  String get productInUse;

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get productDeleted;

  /// No description provided for @productUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product updated'**
  String get productUpdated;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'Current stock'**
  String get currentStock;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'in stock'**
  String get inStock;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @tryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get tryDifferentSearch;

  /// No description provided for @customerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer details'**
  String get customerDetails;

  /// No description provided for @supplierDetails.
  ///
  /// In en, this message translates to:
  /// **'Supplier details'**
  String get supplierDetails;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @editSupplier.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get editSupplier;

  /// No description provided for @customerInUse.
  ///
  /// In en, this message translates to:
  /// **'This customer cannot be deleted because they have sales history.'**
  String get customerInUse;

  /// No description provided for @supplierInUse.
  ///
  /// In en, this message translates to:
  /// **'This supplier cannot be deleted because they have purchase history.'**
  String get supplierInUse;

  /// No description provided for @customerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Customer deleted'**
  String get customerDeleted;

  /// No description provided for @customerUpdated.
  ///
  /// In en, this message translates to:
  /// **'Customer updated'**
  String get customerUpdated;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @totalPurchases.
  ///
  /// In en, this message translates to:
  /// **'Total purchases'**
  String get totalPurchases;

  /// No description provided for @outstandingBalance.
  ///
  /// In en, this message translates to:
  /// **'Outstanding balance'**
  String get outstandingBalance;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @lastOrder.
  ///
  /// In en, this message translates to:
  /// **'Last order'**
  String get lastOrder;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String daysAgo(int days);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @creditUsage.
  ///
  /// In en, this message translates to:
  /// **'Credit usage'**
  String get creditUsage;

  /// No description provided for @creditLimitExceeded.
  ///
  /// In en, this message translates to:
  /// **'Credit limit exceeded'**
  String get creditLimitExceeded;

  /// No description provided for @creditLimitNearlyReached.
  ///
  /// In en, this message translates to:
  /// **'Credit limit nearly reached'**
  String get creditLimitNearlyReached;

  /// No description provided for @purchaseHistory.
  ///
  /// In en, this message translates to:
  /// **'Purchase history'**
  String get purchaseHistory;

  /// No description provided for @noPurchaseHistory.
  ///
  /// In en, this message translates to:
  /// **'No purchases yet'**
  String get noPurchaseHistory;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @callCustomer.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callCustomer;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get sendEmail;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @taxId.
  ///
  /// In en, this message translates to:
  /// **'Tax ID'**
  String get taxId;

  /// No description provided for @contactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get contactPerson;

  /// No description provided for @paymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get paymentTerms;

  /// No description provided for @paymentTermsCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentTermsCash;

  /// No description provided for @paymentTermsDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String paymentTermsDays(int days);

  /// No description provided for @bankAccount.
  ///
  /// In en, this message translates to:
  /// **'Bank account (RIB)'**
  String get bankAccount;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @customerType.
  ///
  /// In en, this message translates to:
  /// **'Customer type'**
  String get customerType;

  /// No description provided for @individual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get individual;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @supplierDeleted.
  ///
  /// In en, this message translates to:
  /// **'Supplier deleted'**
  String get supplierDeleted;

  /// No description provided for @supplierUpdated.
  ///
  /// In en, this message translates to:
  /// **'Supplier updated'**
  String get supplierUpdated;

  /// No description provided for @amountOwed.
  ///
  /// In en, this message translates to:
  /// **'Amount owed'**
  String get amountOwed;

  /// No description provided for @leadTime.
  ///
  /// In en, this message translates to:
  /// **'Lead time'**
  String get leadTime;

  /// No description provided for @deliveryReliability.
  ///
  /// In en, this message translates to:
  /// **'Delivery reliability'**
  String get deliveryReliability;

  /// No description provided for @noDeliveryData.
  ///
  /// In en, this message translates to:
  /// **'No delivery data yet'**
  String get noDeliveryData;

  /// No description provided for @onTimeDeliveries.
  ///
  /// In en, this message translates to:
  /// **'{onTime} of {total} on time'**
  String onTimeDeliveries(int onTime, int total);

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @commercialInfo.
  ///
  /// In en, this message translates to:
  /// **'Commercial information'**
  String get commercialInfo;

  /// No description provided for @totalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total orders'**
  String get totalOrders;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get roleAdmin;

  /// No description provided for @roleFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance manager'**
  String get roleFinance;

  /// No description provided for @roleStock.
  ///
  /// In en, this message translates to:
  /// **'Stock manager'**
  String get roleStock;

  /// No description provided for @roleCommercial.
  ///
  /// In en, this message translates to:
  /// **'Sales rep'**
  String get roleCommercial;

  /// No description provided for @roleEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get roleEmployee;

  /// No description provided for @roleAuditor.
  ///
  /// In en, this message translates to:
  /// **'Auditor'**
  String get roleAuditor;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @intelligence.
  ///
  /// In en, this message translates to:
  /// **'Intelligence'**
  String get intelligence;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again.'**
  String get logoutConfirmMessage;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @vsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs last month'**
  String get vsLastMonth;

  /// No description provided for @noComparison.
  ///
  /// In en, this message translates to:
  /// **'No comparison'**
  String get noComparison;

  /// No description provided for @stockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock value'**
  String get stockValue;

  /// No description provided for @salesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Sales this month'**
  String get salesThisMonth;

  /// No description provided for @revenueTrend.
  ///
  /// In en, this message translates to:
  /// **'Revenue excl. VAT (last 30 days)'**
  String get revenueTrend;

  /// No description provided for @topProducts.
  ///
  /// In en, this message translates to:
  /// **'Top products'**
  String get topProducts;

  /// No description provided for @noSalesYet.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded yet'**
  String get noSalesYet;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @noAlerts.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention'**
  String get noAlerts;

  /// No description provided for @allGood.
  ///
  /// In en, this message translates to:
  /// **'Everything looks good'**
  String get allGood;

  /// No description provided for @lowStockAlert.
  ///
  /// In en, this message translates to:
  /// **'{name} is out of stock'**
  String lowStockAlert(String name);

  /// No description provided for @lowStockWarning.
  ///
  /// In en, this message translates to:
  /// **'{name}: only {qty} left'**
  String lowStockWarning(String name, int qty);

  /// No description provided for @creditExceededAlert.
  ///
  /// In en, this message translates to:
  /// **'{name} is over their credit limit'**
  String creditExceededAlert(String name);

  /// No description provided for @overduePaymentAlert.
  ///
  /// In en, this message translates to:
  /// **'{name}: {days} days overdue'**
  String overduePaymentAlert(String name, int days);

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivity;

  /// No description provided for @noActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get noActivity;

  /// No description provided for @sale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get sale;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchase;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @unitsSold.
  ///
  /// In en, this message translates to:
  /// **'{qty} sold'**
  String unitsSold(int qty);

  /// No description provided for @sku.
  ///
  /// In en, this message translates to:
  /// **'Reference (SKU)'**
  String get sku;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @categoryInUse.
  ///
  /// In en, this message translates to:
  /// **'This category cannot be deleted because products are using it.'**
  String get categoryInUse;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted'**
  String get categoryDeleted;

  /// No description provided for @noCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories'**
  String get noCategories;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get noCategory;

  /// No description provided for @productCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No products} =1{1 product} other{{count} products}}'**
  String productCount(int count);

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @vatRate.
  ///
  /// In en, this message translates to:
  /// **'VAT rate'**
  String get vatRate;

  /// No description provided for @maxThreshold.
  ///
  /// In en, this message translates to:
  /// **'Max threshold'**
  String get maxThreshold;

  /// No description provided for @shelfLocation.
  ///
  /// In en, this message translates to:
  /// **'Shelf location'**
  String get shelfLocation;

  /// No description provided for @defaultSupplier.
  ///
  /// In en, this message translates to:
  /// **'Default supplier'**
  String get defaultSupplier;

  /// No description provided for @saleUnit.
  ///
  /// In en, this message translates to:
  /// **'Sale unit'**
  String get saleUnit;

  /// No description provided for @purchaseUnit.
  ///
  /// In en, this message translates to:
  /// **'Purchase unit'**
  String get purchaseUnit;

  /// No description provided for @unitsPerPurchase.
  ///
  /// In en, this message translates to:
  /// **'Units per purchase unit'**
  String get unitsPerPurchase;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @productActive.
  ///
  /// In en, this message translates to:
  /// **'Product is active'**
  String get productActive;

  /// No description provided for @generalInfo.
  ///
  /// In en, this message translates to:
  /// **'General information'**
  String get generalInfo;

  /// No description provided for @pricingAndVat.
  ///
  /// In en, this message translates to:
  /// **'Pricing & VAT'**
  String get pricingAndVat;

  /// No description provided for @stockSettings.
  ///
  /// In en, this message translates to:
  /// **'Stock settings'**
  String get stockSettings;

  /// No description provided for @unitsAndPackaging.
  ///
  /// In en, this message translates to:
  /// **'Units & packaging'**
  String get unitsAndPackaging;

  /// No description provided for @productDetails.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get productDetails;

  /// No description provided for @stockHistory.
  ///
  /// In en, this message translates to:
  /// **'Stock history'**
  String get stockHistory;

  /// No description provided for @noStockHistory.
  ///
  /// In en, this message translates to:
  /// **'No stock movements yet'**
  String get noStockHistory;

  /// No description provided for @priceHt.
  ///
  /// In en, this message translates to:
  /// **'Price (excl. VAT)'**
  String get priceHt;

  /// No description provided for @priceTtc.
  ///
  /// In en, this message translates to:
  /// **'Price (incl. VAT)'**
  String get priceTtc;

  /// No description provided for @marginAmount.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get marginAmount;

  /// No description provided for @filterByCategory.
  ///
  /// In en, this message translates to:
  /// **'Filter by category'**
  String get filterByCategory;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @showInactive.
  ///
  /// In en, this message translates to:
  /// **'Show inactive'**
  String get showInactive;

  /// No description provided for @subtotalHt.
  ///
  /// In en, this message translates to:
  /// **'Subtotal (excl. VAT)'**
  String get subtotalHt;

  /// No description provided for @totalVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get totalVat;

  /// No description provided for @totalTtc.
  ///
  /// In en, this message translates to:
  /// **'Total (incl. VAT)'**
  String get totalTtc;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @expectedDate.
  ///
  /// In en, this message translates to:
  /// **'Expected delivery'**
  String get expectedDate;

  /// No description provided for @receivedDate.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get receivedDate;

  /// No description provided for @markAsReceived.
  ///
  /// In en, this message translates to:
  /// **'Mark as received'**
  String get markAsReceived;

  /// No description provided for @purchaseReceived.
  ///
  /// In en, this message translates to:
  /// **'Purchase received'**
  String get purchaseReceived;

  /// No description provided for @alreadyReceived.
  ///
  /// In en, this message translates to:
  /// **'This purchase is already received'**
  String get alreadyReceived;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @dueIn.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} days'**
  String dueIn(int days);

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @pendingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Pending delivery'**
  String get pendingDelivery;

  /// No description provided for @lineVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get lineVat;

  /// No description provided for @invoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Invoice details'**
  String get invoiceDetails;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optional;

  /// No description provided for @searchSales.
  ///
  /// In en, this message translates to:
  /// **'Search sales...'**
  String get searchSales;

  /// No description provided for @searchPurchases.
  ///
  /// In en, this message translates to:
  /// **'Search purchases...'**
  String get searchPurchases;

  /// No description provided for @editSale.
  ///
  /// In en, this message translates to:
  /// **'Edit sale'**
  String get editSale;

  /// No description provided for @editPurchase.
  ///
  /// In en, this message translates to:
  /// **'Edit purchase'**
  String get editPurchase;

  /// No description provided for @saleHasPayments.
  ///
  /// In en, this message translates to:
  /// **'This sale cannot be modified or cancelled because payments have been recorded against it.'**
  String get saleHasPayments;

  /// No description provided for @purchaseHasPayments.
  ///
  /// In en, this message translates to:
  /// **'This purchase cannot be modified or cancelled because payments have been recorded against it.'**
  String get purchaseHasPayments;

  /// No description provided for @saleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Sale deleted'**
  String get saleDeleted;

  /// No description provided for @saleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Sale updated'**
  String get saleUpdated;

  /// No description provided for @purchaseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Purchase deleted'**
  String get purchaseDeleted;

  /// No description provided for @purchaseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Purchase updated'**
  String get purchaseUpdated;

  /// No description provided for @stockWillBeRestored.
  ///
  /// In en, this message translates to:
  /// **'The stock will be restored.'**
  String get stockWillBeRestored;

  /// No description provided for @searchWarehouses.
  ///
  /// In en, this message translates to:
  /// **'Search warehouses...'**
  String get searchWarehouses;

  /// No description provided for @newWarehouse.
  ///
  /// In en, this message translates to:
  /// **'New warehouse'**
  String get newWarehouse;

  /// No description provided for @editWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Edit warehouse'**
  String get editWarehouse;

  /// No description provided for @warehouseInUse.
  ///
  /// In en, this message translates to:
  /// **'This warehouse cannot be deleted because it has stock movements.'**
  String get warehouseInUse;

  /// No description provided for @warehouseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Warehouse deleted'**
  String get warehouseDeleted;

  /// No description provided for @warehouseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Warehouse updated'**
  String get warehouseUpdated;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @manager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get manager;

  /// No description provided for @totalUnits.
  ///
  /// In en, this message translates to:
  /// **'Units in stock'**
  String get totalUnits;

  /// No description provided for @distinctProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get distinctProducts;

  /// No description provided for @warehouseActive.
  ///
  /// In en, this message translates to:
  /// **'Warehouse is active'**
  String get warehouseActive;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @newUser.
  ///
  /// In en, this message translates to:
  /// **'New user'**
  String get newUser;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit user'**
  String get editUser;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users...'**
  String get searchUsers;

  /// No description provided for @noUsers.
  ///
  /// In en, this message translates to:
  /// **'No users'**
  String get noUsers;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @passwordReset.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get passwordReset;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect'**
  String get wrongPassword;

  /// No description provided for @emailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already used'**
  String get emailTaken;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmail;

  /// No description provided for @lastAdmin.
  ///
  /// In en, this message translates to:
  /// **'You cannot remove the last administrator'**
  String get lastAdmin;

  /// No description provided for @cannotDeleteSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot delete your own account'**
  String get cannotDeleteSelf;

  /// No description provided for @userHasActivity.
  ///
  /// In en, this message translates to:
  /// **'This user cannot be deleted because they have activity in the system. Deactivate them instead.'**
  String get userHasActivity;

  /// No description provided for @userCreated.
  ///
  /// In en, this message translates to:
  /// **'User created'**
  String get userCreated;

  /// No description provided for @userUpdated.
  ///
  /// In en, this message translates to:
  /// **'User updated'**
  String get userUpdated;

  /// No description provided for @userDeleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted'**
  String get userDeleted;

  /// No description provided for @userActive.
  ///
  /// In en, this message translates to:
  /// **'Account is active'**
  String get userActive;

  /// No description provided for @neverLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Never logged in'**
  String get neverLoggedIn;

  /// No description provided for @lastLogin.
  ///
  /// In en, this message translates to:
  /// **'Last login'**
  String get lastLogin;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @accountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Account security'**
  String get accountSecurity;

  /// No description provided for @accessRights.
  ///
  /// In en, this message translates to:
  /// **'Access rights'**
  String get accessRights;

  /// No description provided for @permissionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} permissions'**
  String permissionsCount(int count);

  /// No description provided for @accountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Contact your administrator.'**
  String get accountDisabled;

  /// No description provided for @forbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this'**
  String get forbidden;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get signUp;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your company on Forever One'**
  String get signUpSubtitle;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'No account yet?'**
  String get noAccountYet;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get backToLogin;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get companyName;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @mainWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Main warehouse'**
  String get mainWarehouse;

  /// No description provided for @createMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Create my account'**
  String get createMyAccount;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Forever One'**
  String get accountCreated;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed, please try again'**
  String get registrationFailed;

  /// No description provided for @companyInfo.
  ///
  /// In en, this message translates to:
  /// **'Your company'**
  String get companyInfo;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @signUpDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'You will be the administrator of this company'**
  String get signUpDisclaimer;

  /// No description provided for @searchCategories.
  ///
  /// In en, this message translates to:
  /// **'Search categories...'**
  String get searchCategories;

  /// No description provided for @partiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get partiallyPaid;

  /// No description provided for @exclVatShort.
  ///
  /// In en, this message translates to:
  /// **'excl. VAT'**
  String get exclVatShort;

  /// No description provided for @reasonOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String reasonOwes(String amount);

  /// No description provided for @reasonNoPurchase.
  ///
  /// In en, this message translates to:
  /// **'No purchase for {days} days'**
  String reasonNoPurchase(int days);

  /// No description provided for @reasonUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get reasonUpToDate;

  /// No description provided for @followUpScore.
  ///
  /// In en, this message translates to:
  /// **'Follow-up score'**
  String get followUpScore;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @expectedOn.
  ///
  /// In en, this message translates to:
  /// **'Expected {date}'**
  String expectedOn(String date);

  /// No description provided for @receivedOn.
  ///
  /// In en, this message translates to:
  /// **'Received {date}'**
  String receivedOn(String date);

  /// No description provided for @unitsInStock.
  ///
  /// In en, this message translates to:
  /// **'{count} units in stock'**
  String unitsInStock(int count);

  /// No description provided for @reasonNeverPurchased.
  ///
  /// In en, this message translates to:
  /// **'No purchase recorded'**
  String get reasonNeverPurchased;

  /// No description provided for @auditCreated.
  ///
  /// In en, this message translates to:
  /// **'{entity} created'**
  String auditCreated(String entity);

  /// No description provided for @auditUpdated.
  ///
  /// In en, this message translates to:
  /// **'{entity} updated'**
  String auditUpdated(String entity);

  /// No description provided for @auditDeleted.
  ///
  /// In en, this message translates to:
  /// **'{entity} deleted'**
  String auditDeleted(String entity);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @aiNoKey.
  ///
  /// In en, this message translates to:
  /// **'The AI assistant isn\'t configured yet. Ask your administrator to add the API key.'**
  String get aiNoKey;

  /// No description provided for @aiQuota.
  ///
  /// In en, this message translates to:
  /// **'The AI assistant has reached its usage limit. Please try again later.'**
  String get aiQuota;

  /// No description provided for @aiNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the AI assistant. Check the connection and try again.'**
  String get aiNetwork;

  /// No description provided for @aiBlocked.
  ///
  /// In en, this message translates to:
  /// **'The assistant couldn\'t answer that question.'**
  String get aiBlocked;

  /// No description provided for @aiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI assistant is temporarily unavailable.'**
  String get aiUnavailable;

  /// No description provided for @andOtherProducts.
  ///
  /// In en, this message translates to:
  /// **'and {count} other products'**
  String andOtherProducts(int count);

  /// No description provided for @localData.
  ///
  /// In en, this message translates to:
  /// **'Local data'**
  String get localData;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @collapseSidebar.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get collapseSidebar;

  /// No description provided for @expandSidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get expandSidebar;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your connection and try again.'**
  String get serverUnreachable;

  /// No description provided for @loadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page'**
  String get loadFailedTitle;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @removeLine.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get removeLine;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get noNotifications;

  /// No description provided for @noNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Stock, payment and delivery alerts will appear here.'**
  String get noNotificationsHint;

  /// No description provided for @notifOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get notifOutOfStock;

  /// No description provided for @notifLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get notifLowStock;

  /// No description provided for @notifOverduePayments.
  ///
  /// In en, this message translates to:
  /// **'Overdue customer payments'**
  String get notifOverduePayments;

  /// No description provided for @notifCreditExceeded.
  ///
  /// In en, this message translates to:
  /// **'Credit limit exceeded'**
  String get notifCreditExceeded;

  /// No description provided for @notifSupplierPaymentsDue.
  ///
  /// In en, this message translates to:
  /// **'Supplier payments due'**
  String get notifSupplierPaymentsDue;

  /// No description provided for @notifPendingDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Pending deliveries'**
  String get notifPendingDeliveries;

  /// No description provided for @notifStockLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left · minimum {min}'**
  String notifStockLeft(String count, String min);

  /// No description provided for @notifDaysOverdue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day overdue} other{{days} days overdue}}'**
  String notifDaysOverdue(int days);

  /// No description provided for @notifDueInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Due tomorrow} other{Due in {days} days}}'**
  String notifDueInDays(int days);

  /// No description provided for @notifDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get notifDueToday;

  /// No description provided for @notifExpectedInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Expected today} =1{Expected tomorrow} other{Expected in {days} days}}'**
  String notifExpectedInDays(int days);

  /// No description provided for @notifDeliveryLate.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day late} other{{days} days late}}'**
  String notifDeliveryLate(int days);

  /// No description provided for @notifNoDate.
  ///
  /// In en, this message translates to:
  /// **'No delivery date'**
  String get notifNoDate;

  /// No description provided for @notifOverLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit {limit}'**
  String notifOverLimit(String limit);

  /// No description provided for @alertsBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 alert} other{{count} alerts}}'**
  String alertsBanner(int count);

  /// No description provided for @alertsOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'{count} out of stock'**
  String alertsOutOfStock(int count);

  /// No description provided for @alertsLowStock.
  ///
  /// In en, this message translates to:
  /// **'{count} low stock'**
  String alertsLowStock(int count);

  /// No description provided for @alertsOverdue.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue payments'**
  String alertsOverdue(int count);

  /// No description provided for @alertsOther.
  ///
  /// In en, this message translates to:
  /// **'{count} other'**
  String alertsOther(int count);

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabCopilot.
  ///
  /// In en, this message translates to:
  /// **'Copilot'**
  String get tabCopilot;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @scanShort.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanShort;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @revenueThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Revenue excl. VAT this month'**
  String get revenueThisMonth;

  /// No description provided for @downloadPdfReport.
  ///
  /// In en, this message translates to:
  /// **'Download PDF report'**
  String get downloadPdfReport;

  /// No description provided for @colVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get colVat;

  /// No description provided for @colMargin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get colMargin;

  /// No description provided for @colBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get colBalance;

  /// No description provided for @colProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get colProducts;

  /// No description provided for @colPriceInclVat.
  ///
  /// In en, this message translates to:
  /// **'Price incl. VAT'**
  String get colPriceInclVat;

  /// No description provided for @colTotalInclVat.
  ///
  /// In en, this message translates to:
  /// **'Total incl. VAT'**
  String get colTotalInclVat;

  /// No description provided for @colSku.
  ///
  /// In en, this message translates to:
  /// **'SKU'**
  String get colSku;

  /// No description provided for @statusOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get statusOutOfStock;

  /// No description provided for @statusLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get statusLowStock;

  /// No description provided for @statusUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get statusUpToDate;

  /// No description provided for @statusOverLimit.
  ///
  /// In en, this message translates to:
  /// **'Over limit'**
  String get statusOverLimit;

  /// No description provided for @statusToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get statusToPay;

  /// No description provided for @statusPendingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Pending delivery'**
  String get statusPendingDelivery;

  /// No description provided for @statusNoBalance.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get statusNoBalance;

  /// No description provided for @statusLateDelivery.
  ///
  /// In en, this message translates to:
  /// **'Late delivery'**
  String get statusLateDelivery;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @lines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get lines;

  /// No description provided for @qtyShort.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qtyShort;

  /// No description provided for @removeLineTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get removeLineTooltip;

  /// No description provided for @minimum.
  ///
  /// In en, this message translates to:
  /// **'Min.'**
  String get minimum;

  /// No description provided for @suggestedOrder.
  ///
  /// In en, this message translates to:
  /// **'To order'**
  String get suggestedOrder;

  /// No description provided for @lastSale.
  ///
  /// In en, this message translates to:
  /// **'Last sale'**
  String get lastSale;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errGeneric;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your connection.'**
  String get errNetwork;

  /// No description provided for @errLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the data.'**
  String get errLoadFailed;

  /// No description provided for @errSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the changes.'**
  String get errSaveFailed;

  /// No description provided for @errDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete this item.'**
  String get errDeleteFailed;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errInvalidCredentials;

  /// No description provided for @errLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get errLoginFailed;

  /// No description provided for @errSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errSessionExpired;

  /// No description provided for @errMissingFields.
  ///
  /// In en, this message translates to:
  /// **'Some required information is missing.'**
  String get errMissingFields;

  /// No description provided for @errFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'{field} is required.'**
  String errFieldRequired(String field);

  /// No description provided for @errNameRequired.
  ///
  /// In en, this message translates to:
  /// **'A name is required.'**
  String get errNameRequired;

  /// No description provided for @errLinesRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line.'**
  String get errLinesRequired;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get errNotFound;

  /// No description provided for @errInvalidRole.
  ///
  /// In en, this message translates to:
  /// **'This role is not valid.'**
  String get errInvalidRole;

  /// No description provided for @errInvalidPaymentTarget.
  ///
  /// In en, this message translates to:
  /// **'A payment must be for a sale or a purchase, not both.'**
  String get errInvalidPaymentTarget;

  /// No description provided for @errNoImage.
  ///
  /// In en, this message translates to:
  /// **'No image was received.'**
  String get errNoImage;

  /// No description provided for @errUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The image could not be saved.'**
  String get errUploadFailed;

  /// No description provided for @purchaseAlreadyReceived.
  ///
  /// In en, this message translates to:
  /// **'This purchase has already been received.'**
  String get purchaseAlreadyReceived;

  /// No description provided for @reportReady.
  ///
  /// In en, this message translates to:
  /// **'Report downloaded'**
  String get reportReady;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t generate the report. Please try again.'**
  String get reportFailed;

  /// No description provided for @auditSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get auditSignedIn;

  /// No description provided for @auditProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get auditProfileUpdated;

  /// No description provided for @tableResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String tableResults(int count);

  /// No description provided for @tableRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} of {total}'**
  String tableRange(int from, int to, int total);

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get periodLast30Days;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAll;

  /// No description provided for @statusReorderSoon.
  ///
  /// In en, this message translates to:
  /// **'Reorder soon'**
  String get statusReorderSoon;

  /// No description provided for @activeFilter.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeFilter;

  /// No description provided for @navGroupSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get navGroupSales;

  /// No description provided for @navGroupPurchasing.
  ///
  /// In en, this message translates to:
  /// **'Purchasing'**
  String get navGroupPurchasing;

  /// No description provided for @navGroupInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navGroupInventory;

  /// No description provided for @navGroupIntelligence.
  ///
  /// In en, this message translates to:
  /// **'Intelligence'**
  String get navGroupIntelligence;

  /// No description provided for @navGroupAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get navGroupAdmin;

  /// No description provided for @askAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get askAi;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open my profile'**
  String get openProfile;

  /// No description provided for @statInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Invoiced · incl. VAT'**
  String get statInvoiced;

  /// No description provided for @statPurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get statPurchased;

  /// No description provided for @toCollect.
  ///
  /// In en, this message translates to:
  /// **'To collect · incl. VAT'**
  String get toCollect;

  /// No description provided for @issuedOn.
  ///
  /// In en, this message translates to:
  /// **'Issued {date}'**
  String issuedOn(String date);

  /// No description provided for @period7d.
  ///
  /// In en, this message translates to:
  /// **'7D'**
  String get period7d;

  /// No description provided for @period30d.
  ///
  /// In en, this message translates to:
  /// **'30D'**
  String get period30d;

  /// No description provided for @period90d.
  ///
  /// In en, this message translates to:
  /// **'90D'**
  String get period90d;

  /// No description provided for @period12m.
  ///
  /// In en, this message translates to:
  /// **'12M'**
  String get period12m;

  /// No description provided for @chartPeriod.
  ///
  /// In en, this message translates to:
  /// **'Chart period'**
  String get chartPeriod;

  /// No description provided for @thisPeriod.
  ///
  /// In en, this message translates to:
  /// **'This period'**
  String get thisPeriod;

  /// No description provided for @previousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get previousPeriod;

  /// No description provided for @netPosition.
  ///
  /// In en, this message translates to:
  /// **'Net position · incl. VAT'**
  String get netPosition;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @allClear.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention.'**
  String get allClear;

  /// No description provided for @noSalesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period'**
  String get noSalesInPeriod;

  /// No description provided for @chartLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this period.'**
  String get chartLoadFailed;

  /// No description provided for @overdueInvoices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No overdue invoice} =1{1 overdue invoice} other{{count} overdue invoices}}'**
  String overdueInvoices(int count);

  /// No description provided for @lowStockProducts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All products in stock} =1{1 product to reorder} other{{count} products to reorder}}'**
  String lowStockProducts(int count);

  /// No description provided for @revenueTrendLabel.
  ///
  /// In en, this message translates to:
  /// **'Revenue excl. VAT trend, {amount} in this period'**
  String revenueTrendLabel(String amount);

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @cashPosition.
  ///
  /// In en, this message translates to:
  /// **'Cash position'**
  String get cashPosition;

  /// No description provided for @moreShort.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreShort;

  /// No description provided for @toReorder.
  ///
  /// In en, this message translates to:
  /// **'To reorder'**
  String get toReorder;

  /// No description provided for @lowOrOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Low or out of stock'**
  String get lowOrOutOfStock;

  /// No description provided for @tabStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get tabStock;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @callAction.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callAction;

  /// No description provided for @emailAction.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailAction;

  /// No description provided for @messageAction.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageAction;

  /// No description provided for @stockLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String stockLeft(String count);

  /// No description provided for @owesYouMost.
  ///
  /// In en, this message translates to:
  /// **'Owe you the most'**
  String get owesYouMost;

  /// No description provided for @oldestSupplierBills.
  ///
  /// In en, this message translates to:
  /// **'Oldest supplier bills'**
  String get oldestSupplierBills;

  /// No description provided for @suppliersToPayFirst.
  ///
  /// In en, this message translates to:
  /// **'Suppliers to pay first'**
  String get suppliersToPayFirst;

  /// No description provided for @reportTypeDirector.
  ///
  /// In en, this message translates to:
  /// **'Director report'**
  String get reportTypeDirector;

  /// No description provided for @auditEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String auditEntries(int count);

  /// No description provided for @auditEntriesFiltered.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} entries'**
  String auditEntriesFiltered(int shown, int total);

  /// No description provided for @statusInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get statusInStock;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @scanCode.
  ///
  /// In en, this message translates to:
  /// **'Scan a code'**
  String get scanCode;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @cityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sfax'**
  String get cityHint;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 74 123 456'**
  String get phoneHint;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. name@company.tn'**
  String get emailHint;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @copilot.
  ///
  /// In en, this message translates to:
  /// **'Copilot'**
  String get copilot;

  /// No description provided for @productsAndCategories.
  ///
  /// In en, this message translates to:
  /// **'Products & categories'**
  String get productsAndCategories;

  /// No description provided for @notifLateDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Late deliveries'**
  String get notifLateDeliveries;

  /// No description provided for @pdfReport.
  ///
  /// In en, this message translates to:
  /// **'PDF report'**
  String get pdfReport;

  /// No description provided for @notifExpectedLate.
  ///
  /// In en, this message translates to:
  /// **'expected {date}, {days, plural, =1{1 day late} other{{days} days late}}'**
  String notifExpectedLate(String date, int days);

  /// No description provided for @overduePayments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No overdue payment} =1{1 overdue payment} other{{count} overdue payments}}'**
  String overduePayments(int count);

  /// No description provided for @sortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'newest first'**
  String get sortNewestFirst;

  /// No description provided for @sortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'oldest first'**
  String get sortOldestFirst;

  /// No description provided for @reasonOwesOverdue.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount} · {overdue} overdue, {days, plural, =1{1 day late} other{{days} days late}}'**
  String reasonOwesOverdue(String amount, String overdue, int days);

  /// No description provided for @reasonOwesNotDue.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount} · not due yet'**
  String reasonOwesNotDue(String amount);

  /// No description provided for @alreadyCancelled.
  ///
  /// In en, this message translates to:
  /// **'This document is already cancelled.'**
  String get alreadyCancelled;

  /// No description provided for @cancelSale.
  ///
  /// In en, this message translates to:
  /// **'Cancel sale'**
  String get cancelSale;

  /// No description provided for @cancelSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel {number}?'**
  String cancelSaleTitle(String number);

  /// No description provided for @cancelSaleMessage.
  ///
  /// In en, this message translates to:
  /// **'The invoice stays on record with its number and is marked Cancelled. A credit note is issued and the stock comes back.'**
  String get cancelSaleMessage;

  /// No description provided for @cancelReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get cancelReasonLabel;

  /// No description provided for @cancelReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason'**
  String get cancelReasonRequired;

  /// No description provided for @keepSale.
  ///
  /// In en, this message translates to:
  /// **'Keep the sale'**
  String get keepSale;

  /// No description provided for @saleCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sale cancelled · credit note {number}'**
  String saleCancelled(String number);

  /// No description provided for @creditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get creditNote;

  /// No description provided for @cancelReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get cancelReason;

  /// No description provided for @cancelPurchase.
  ///
  /// In en, this message translates to:
  /// **'Cancel purchase'**
  String get cancelPurchase;

  /// No description provided for @cancelPurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel {number}?'**
  String cancelPurchaseTitle(String number);

  /// No description provided for @cancelPurchaseMessage.
  ///
  /// In en, this message translates to:
  /// **'The order stays on record with its number and is marked Cancelled. Goods already received leave the stock again.'**
  String get cancelPurchaseMessage;

  /// No description provided for @keepPurchase.
  ///
  /// In en, this message translates to:
  /// **'Keep the purchase'**
  String get keepPurchase;

  /// No description provided for @purchaseCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled'**
  String get purchaseCancelled;

  /// No description provided for @movementReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get movementReturn;

  /// No description provided for @toCollectShort.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get toCollectShort;

  /// No description provided for @inclVat.
  ///
  /// In en, this message translates to:
  /// **'incl. VAT'**
  String get inclVat;

  /// No description provided for @movementReturnNote.
  ///
  /// In en, this message translates to:
  /// **'Return · {number} cancelled'**
  String movementReturnNote(String number);

  /// No description provided for @saleCancelledAction.
  ///
  /// In en, this message translates to:
  /// **'Sale cancelled'**
  String get saleCancelledAction;

  /// No description provided for @sortOldestSaleFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest sale first'**
  String get sortOldestSaleFirst;

  /// No description provided for @sortNewestSaleFirst.
  ///
  /// In en, this message translates to:
  /// **'Most recent sale first'**
  String get sortNewestSaleFirst;

  /// No description provided for @sortHighestFirst.
  ///
  /// In en, this message translates to:
  /// **'highest first'**
  String get sortHighestFirst;

  /// No description provided for @sortLowestFirst.
  ///
  /// In en, this message translates to:
  /// **'lowest first'**
  String get sortLowestFirst;

  /// No description provided for @sortAZ.
  ///
  /// In en, this message translates to:
  /// **'A → Z'**
  String get sortAZ;

  /// No description provided for @sortZA.
  ///
  /// In en, this message translates to:
  /// **'Z → A'**
  String get sortZA;

  /// No description provided for @salesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sale} other{{count} sales}}'**
  String salesCount(int count);

  /// No description provided for @customersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer} other{{count} customers}}'**
  String customersCount(int count);

  /// No description provided for @purchasesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 purchase} other{{count} purchases}}'**
  String purchasesCount(int count);

  /// No description provided for @suppliersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 supplier} other{{count} suppliers}}'**
  String suppliersCount(int count);

  /// No description provided for @warehousesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 warehouse} other{{count} warehouses}}'**
  String warehousesCount(int count);

  /// No description provided for @usersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 user} other{{count} users}}'**
  String usersCount(int count);

  /// No description provided for @categoriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{count} categories}}'**
  String categoriesCount(int count);

  /// No description provided for @productsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String productsCount(int count);

  /// No description provided for @overdueDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Overdue} =1{Overdue · 1 day} other{Overdue · {days} days}}'**
  String overdueDays(int days);

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get totalAmount;

  /// No description provided for @lineItems.
  ///
  /// In en, this message translates to:
  /// **'Line items'**
  String get lineItems;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @selectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select a customer'**
  String get selectCustomer;

  /// No description provided for @selectWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Select a warehouse'**
  String get selectWarehouse;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select a product'**
  String get selectProduct;

  /// No description provided for @addAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addAction;

  /// No description provided for @customerOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String customerOwes(String amount);

  /// No description provided for @customerLimit.
  ///
  /// In en, this message translates to:
  /// **'limit {amount}'**
  String customerLimit(String amount);

  /// No description provided for @nothingOwed.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed'**
  String get nothingOwed;

  /// No description provided for @inStockN.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String inStockN(int count);

  /// No description provided for @onlyNInStock.
  ///
  /// In en, this message translates to:
  /// **'Only {count} in stock'**
  String onlyNInStock(int count);

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @chooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get chooseAction;

  /// No description provided for @searchByNameOrCode.
  ///
  /// In en, this message translates to:
  /// **'Search name or code'**
  String get searchByNameOrCode;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Product code'**
  String get productCode;

  /// No description provided for @minimumN.
  ///
  /// In en, this message translates to:
  /// **'Minimum {count}'**
  String minimumN(int count);

  /// No description provided for @unitsOf.
  ///
  /// In en, this message translates to:
  /// **'{unit} of {count}'**
  String unitsOf(String unit, int count);

  /// No description provided for @selectWarehouse2.
  ///
  /// In en, this message translates to:
  /// **'Select a warehouse'**
  String get selectWarehouse2;

  /// No description provided for @enterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get enterQuantity;

  /// No description provided for @reasonNotes.
  ///
  /// In en, this message translates to:
  /// **'Reason / notes'**
  String get reasonNotes;

  /// No description provided for @reasonHint.
  ///
  /// In en, this message translates to:
  /// **'Add any reference numbers or reasons…'**
  String get reasonHint;

  /// No description provided for @hintProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get hintProductName;

  /// No description provided for @hintDescription.
  ///
  /// In en, this message translates to:
  /// **'Optional description'**
  String get hintDescription;

  /// No description provided for @hintSaleUnit.
  ///
  /// In en, this message translates to:
  /// **'e.g. piece, bottle, kg'**
  String get hintSaleUnit;

  /// No description provided for @hintPurchaseUnit.
  ///
  /// In en, this message translates to:
  /// **'e.g. carton, pack, bag'**
  String get hintPurchaseUnit;

  /// No description provided for @hintUnitsPer.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12'**
  String get hintUnitsPer;

  /// No description provided for @hintShelf.
  ///
  /// In en, this message translates to:
  /// **'e.g. Shelf A3'**
  String get hintShelf;

  /// No description provided for @hintNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional notes…'**
  String get hintNotes;

  /// No description provided for @noSupplier.
  ///
  /// In en, this message translates to:
  /// **'No supplier'**
  String get noSupplier;

  /// No description provided for @hintCategoryName.
  ///
  /// In en, this message translates to:
  /// **'e.g. Canned food'**
  String get hintCategoryName;

  /// No description provided for @hintWarehouseName.
  ///
  /// In en, this message translates to:
  /// **'e.g. Main store'**
  String get hintWarehouseName;

  /// No description provided for @hintWarehouseCode.
  ///
  /// In en, this message translates to:
  /// **'e.g. WH-02'**
  String get hintWarehouseCode;

  /// No description provided for @hintLocation.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sfax, Route de Tunis'**
  String get hintLocation;

  /// No description provided for @hintAddress.
  ///
  /// In en, this message translates to:
  /// **'Street, city'**
  String get hintAddress;

  /// No description provided for @hintManager.
  ///
  /// In en, this message translates to:
  /// **'Manager name'**
  String get hintManager;

  /// No description provided for @hintPhone.
  ///
  /// In en, this message translates to:
  /// **'e.g. 20 123 456'**
  String get hintPhone;

  /// No description provided for @amountOfLimit.
  ///
  /// In en, this message translates to:
  /// **'{amount} of {limit}'**
  String amountOfLimit(String amount, String limit);

  /// No description provided for @purchasesPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Purchases per month'**
  String get purchasesPerMonth;

  /// No description provided for @recentInvoices.
  ///
  /// In en, this message translates to:
  /// **'Recent invoices'**
  String get recentInvoices;

  /// No description provided for @hintBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business or person name'**
  String get hintBusinessName;

  /// No description provided for @hintEmail.
  ///
  /// In en, this message translates to:
  /// **'name@company.tn'**
  String get hintEmail;

  /// No description provided for @selectSupplier.
  ///
  /// In en, this message translates to:
  /// **'Select a supplier'**
  String get selectSupplier;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// No description provided for @hintSupplierName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get hintSupplierName;

  /// No description provided for @hintContactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get hintContactPerson;

  /// No description provided for @chipStock.
  ///
  /// In en, this message translates to:
  /// **'stock {count}'**
  String chipStock(int count);

  /// No description provided for @chipMin.
  ///
  /// In en, this message translates to:
  /// **'min {count}'**
  String chipMin(int count);

  /// No description provided for @chipToOrder.
  ///
  /// In en, this message translates to:
  /// **'to order {value}'**
  String chipToOrder(String value);

  /// No description provided for @scanTipFlat.
  ///
  /// In en, this message translates to:
  /// **'Place the invoice on a flat surface'**
  String get scanTipFlat;

  /// No description provided for @scanTipLight.
  ///
  /// In en, this message translates to:
  /// **'Use good lighting'**
  String get scanTipLight;

  /// No description provided for @scanTipTotal.
  ///
  /// In en, this message translates to:
  /// **'Make sure the total is visible'**
  String get scanTipTotal;

  /// No description provided for @scanAnother.
  ///
  /// In en, this message translates to:
  /// **'Scan another'**
  String get scanAnother;

  /// No description provided for @dateFormatHint.
  ///
  /// In en, this message translates to:
  /// **'dd/mm/yyyy'**
  String get dateFormatHint;

  /// No description provided for @hintFullName.
  ///
  /// In en, this message translates to:
  /// **'First and last name'**
  String get hintFullName;

  /// No description provided for @hintPasswordMin.
  ///
  /// In en, this message translates to:
  /// **'8 characters minimum'**
  String get hintPasswordMin;

  /// No description provided for @sortAndFilter.
  ///
  /// In en, this message translates to:
  /// **'Sort and filter'**
  String get sortAndFilter;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilters;

  /// No description provided for @showResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{Show 1 result} other{Show {count} results}}'**
  String showResults(int count);

  /// No description provided for @scanProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a product'**
  String get scanProductTitle;

  /// No description provided for @scanProductHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the product\'s barcode'**
  String get scanProductHint;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Allow it in the phone settings to scan barcodes.'**
  String get cameraDenied;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera can\'t be opened on this device.'**
  String get cameraUnavailable;

  /// No description provided for @flashlight.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get flashlight;

  /// No description provided for @noProductForCode.
  ///
  /// In en, this message translates to:
  /// **'No product has the code {code}.'**
  String noProductForCode(String code);

  /// No description provided for @revenueLastDays.
  ///
  /// In en, this message translates to:
  /// **'Revenue excl. VAT · last {days} days'**
  String revenueLastDays(int days);

  /// No description provided for @revenueLast12Months.
  ///
  /// In en, this message translates to:
  /// **'Revenue excl. VAT · last 12 months'**
  String get revenueLast12Months;

  /// No description provided for @vsPreviousDays.
  ///
  /// In en, this message translates to:
  /// **'vs previous {days} days'**
  String vsPreviousDays(int days);

  /// No description provided for @vsPrevious12Months.
  ///
  /// In en, this message translates to:
  /// **'vs previous 12 months'**
  String get vsPrevious12Months;

  /// No description provided for @productSavedWithCode.
  ///
  /// In en, this message translates to:
  /// **'Product saved · code {code}'**
  String productSavedWithCode(String code);

  /// No description provided for @productCodeAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Automatic if left empty'**
  String get productCodeAutoHint;

  /// No description provided for @skuTaken.
  ///
  /// In en, this message translates to:
  /// **'This product code is already used by another product.'**
  String get skuTaken;

  /// No description provided for @saleCreatedNumber.
  ///
  /// In en, this message translates to:
  /// **'Sale {number} created · Total {total} DT'**
  String saleCreatedNumber(String number, String total);

  /// No description provided for @purchaseRecordedNumber.
  ///
  /// In en, this message translates to:
  /// **'Purchase {number} recorded · Total {total} DT'**
  String purchaseRecordedNumber(String number, String total);

  /// No description provided for @inclVatShort.
  ///
  /// In en, this message translates to:
  /// **'incl. VAT'**
  String get inclVatShort;

  /// No description provided for @rowActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Press and hold a row for more actions'**
  String get rowActionsHint;

  /// No description provided for @recentMovements.
  ///
  /// In en, this message translates to:
  /// **'Recent movements'**
  String get recentMovements;

  /// No description provided for @reportPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your PDF report… this can take about 15 seconds'**
  String get reportPreparing;

  /// No description provided for @movementFromSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get movementFromSale;

  /// No description provided for @movementFromPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get movementFromPurchase;

  /// No description provided for @logoutConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutConfirmAction;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @notifInvoicesOverdue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invoice overdue} other{{count} invoices overdue}}'**
  String notifInvoicesOverdue(int count);

  /// No description provided for @leavePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this page?'**
  String get leavePageTitle;

  /// No description provided for @leavePageBody.
  ///
  /// In en, this message translates to:
  /// **'What you typed will be lost.'**
  String get leavePageBody;

  /// No description provided for @leavePage.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leavePage;

  /// No description provided for @pagePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get pagePrevious;

  /// No description provided for @pageNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get pageNext;

  /// No description provided for @openInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open invoice'**
  String get openInvoice;

  /// No description provided for @colType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get colType;

  /// No description provided for @colSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get colSource;

  /// No description provided for @openProduct.
  ///
  /// In en, this message translates to:
  /// **'Open product'**
  String get openProduct;

  /// No description provided for @purchaseDetails.
  ///
  /// In en, this message translates to:
  /// **'Purchase details'**
  String get purchaseDetails;

  /// No description provided for @openCustomer.
  ///
  /// In en, this message translates to:
  /// **'Open customer'**
  String get openCustomer;

  /// No description provided for @openSupplier.
  ///
  /// In en, this message translates to:
  /// **'Open supplier'**
  String get openSupplier;

  /// No description provided for @colCoverage.
  ///
  /// In en, this message translates to:
  /// **'Days of coverage'**
  String get colCoverage;

  /// No description provided for @colDailySales.
  ///
  /// In en, this message translates to:
  /// **'Daily sales'**
  String get colDailySales;

  /// No description provided for @perDayRate.
  ///
  /// In en, this message translates to:
  /// **'{value}/day'**
  String perDayRate(Object value);

  /// No description provided for @colAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get colAction;

  /// No description provided for @colDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get colDetails;

  /// No description provided for @colDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get colDateTime;

  /// No description provided for @colInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get colInvoice;

  /// No description provided for @colOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get colOrder;

  /// No description provided for @alertsOverdueCustomers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 overdue customer} other{{count} overdue customers}}'**
  String alertsOverdueCustomers(num count);

  /// No description provided for @alertsLateDeliveries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 late delivery} other{{count} late deliveries}}'**
  String alertsLateDeliveries(num count);

  /// No description provided for @alertsOverLimit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 customer over credit limit} other{{count} customers over credit limit}}'**
  String alertsOverLimit(num count);

  /// No description provided for @alertsSupplierBills.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 supplier bill due} other{{count} supplier bills due}}'**
  String alertsSupplierBills(num count);

  /// No description provided for @alertsExpectedDeliveries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 delivery expected} other{{count} deliveries expected}}'**
  String alertsExpectedDeliveries(num count);

  /// No description provided for @noAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this page'**
  String get noAccessTitle;

  /// No description provided for @noAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Your role doesn\'t include this page. If you need it, ask an administrator.'**
  String get noAccessBody;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @tabMovements.
  ///
  /// In en, this message translates to:
  /// **'Movements'**
  String get tabMovements;

  /// No description provided for @correctAction.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correctAction;

  /// No description provided for @correctSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct {number}?'**
  String correctSaleTitle(String number);

  /// No description provided for @correctSaleMessage.
  ///
  /// In en, this message translates to:
  /// **'A confirmed invoice can\'t be changed. Correct cancels it (credit note, stock comes back) and opens a new sale with the same lines. Fix them and confirm: the new invoice gets the next number.'**
  String get correctSaleMessage;

  /// No description provided for @correctPurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct {number}?'**
  String correctPurchaseTitle(String number);

  /// No description provided for @correctPurchaseMessage.
  ///
  /// In en, this message translates to:
  /// **'A received purchase can\'t be changed. Correct cancels it (its stock leaves again) and opens a new purchase with the same lines. Fix them and confirm: the new order gets the next number.'**
  String get correctPurchaseMessage;

  /// No description provided for @correctingSaleBanner.
  ///
  /// In en, this message translates to:
  /// **'{number} is cancelled (credit note {creditNote}). Fix the lines below and confirm the new invoice.'**
  String correctingSaleBanner(String number, String creditNote);

  /// No description provided for @correctingPurchaseBanner.
  ///
  /// In en, this message translates to:
  /// **'{number} is cancelled. Fix the lines below and confirm the new purchase.'**
  String correctingPurchaseBanner(String number);

  /// No description provided for @correctsNote.
  ///
  /// In en, this message translates to:
  /// **'Corrects {number}'**
  String correctsNote(String number);

  /// No description provided for @correctSaleTopTitle.
  ///
  /// In en, this message translates to:
  /// **'Corrected sale'**
  String get correctSaleTopTitle;

  /// No description provided for @correctPurchaseTopTitle.
  ///
  /// In en, this message translates to:
  /// **'Corrected purchase'**
  String get correctPurchaseTopTitle;

  /// No description provided for @editNotes.
  ///
  /// In en, this message translates to:
  /// **'Edit notes'**
  String get editNotes;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get noNotes;

  /// No description provided for @notesSaved.
  ///
  /// In en, this message translates to:
  /// **'Notes saved'**
  String get notesSaved;

  /// No description provided for @creditNotePdf.
  ///
  /// In en, this message translates to:
  /// **'Credit note (PDF)'**
  String get creditNotePdf;

  /// No description provided for @creditNotePreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the credit note…'**
  String get creditNotePreparing;

  /// No description provided for @creditNoteReady.
  ///
  /// In en, this message translates to:
  /// **'Credit note ready'**
  String get creditNoteReady;

  /// No description provided for @creditNoteFailed.
  ///
  /// In en, this message translates to:
  /// **'The credit note couldn\'t be downloaded. Try again.'**
  String get creditNoteFailed;

  /// No description provided for @saleLocked.
  ///
  /// In en, this message translates to:
  /// **'A confirmed invoice can\'t be changed. Use Correct to cancel it and issue a new one.'**
  String get saleLocked;

  /// No description provided for @purchaseLocked.
  ///
  /// In en, this message translates to:
  /// **'A received purchase can\'t be changed. Use Correct to cancel it and enter a new one.'**
  String get purchaseLocked;

  /// No description provided for @stampDuty.
  ///
  /// In en, this message translates to:
  /// **'Stamp duty (timbre fiscal)'**
  String get stampDuty;

  /// No description provided for @docOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get docOpen;

  /// No description provided for @docDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get docDownload;

  /// No description provided for @docShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get docShare;

  /// No description provided for @invoiceDocument.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceDocument;

  /// No description provided for @invoicePdf.
  ///
  /// In en, this message translates to:
  /// **'Invoice (PDF)'**
  String get invoicePdf;

  /// No description provided for @invoicePreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the invoice…'**
  String get invoicePreparing;

  /// No description provided for @invoiceReady.
  ///
  /// In en, this message translates to:
  /// **'Invoice ready'**
  String get invoiceReady;

  /// No description provided for @invoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'The invoice couldn\'t be downloaded. Try again.'**
  String get invoiceFailed;

  /// No description provided for @documentSaved.
  ///
  /// In en, this message translates to:
  /// **'{filename} saved'**
  String documentSaved(String filename);

  /// No description provided for @shareInvoiceText.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}'**
  String shareInvoiceText(String number);

  /// No description provided for @shareCreditNoteText.
  ///
  /// In en, this message translates to:
  /// **'Credit note {number} for invoice {invoice}'**
  String shareCreditNoteText(String number, String invoice);

  /// No description provided for @companySettings.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get companySettings;

  /// No description provided for @companySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Printed on your invoices'**
  String get companySubtitle;

  /// No description provided for @companyHelp.
  ///
  /// In en, this message translates to:
  /// **'These details are printed at the top of every invoice and credit note.'**
  String get companyHelp;

  /// No description provided for @companyIdentity.
  ///
  /// In en, this message translates to:
  /// **'Name and contact'**
  String get companyIdentity;

  /// No description provided for @companyLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal identifiers'**
  String get companyLegal;

  /// No description provided for @companyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the company name'**
  String get companyNameRequired;

  /// No description provided for @taxIdMf.
  ///
  /// In en, this message translates to:
  /// **'Tax ID (matricule fiscal)'**
  String get taxIdMf;

  /// No description provided for @tradeRegister.
  ///
  /// In en, this message translates to:
  /// **'Trade register (RC)'**
  String get tradeRegister;

  /// No description provided for @companySaved.
  ///
  /// In en, this message translates to:
  /// **'Company details saved'**
  String get companySaved;

  /// No description provided for @discardSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this sale?'**
  String get discardSaleTitle;

  /// No description provided for @discardPurchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this purchase?'**
  String get discardPurchaseTitle;

  /// No description provided for @discardPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this payment?'**
  String get discardPaymentTitle;

  /// No description provided for @discardMovementTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this movement?'**
  String get discardMovementTitle;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'What you entered will be lost.'**
  String get discardBody;

  /// No description provided for @discardCorrectionBody.
  ///
  /// In en, this message translates to:
  /// **'What you entered will be lost, and the cancelled invoice stays cancelled with no replacement.'**
  String get discardCorrectionBody;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardAction;

  /// No description provided for @stampDutySwitchHint.
  ///
  /// In en, this message translates to:
  /// **'{amount} · on for companies, off for individuals by default'**
  String stampDutySwitchHint(String amount);

  /// No description provided for @awaitingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Awaiting delivery'**
  String get awaitingDelivery;

  /// No description provided for @awaitingDeliveryLate.
  ///
  /// In en, this message translates to:
  /// **'{count} · {late} late'**
  String awaitingDeliveryLate(int count, int late);

  /// No description provided for @errInvalidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole quantity of 1 or more.'**
  String get errInvalidQuantity;

  /// No description provided for @errInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'This amount isn\'t valid.'**
  String get errInvalidAmount;

  /// No description provided for @errInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'One of the numbers isn\'t valid.'**
  String get errInvalidNumber;

  /// No description provided for @errInvalidDate.
  ///
  /// In en, this message translates to:
  /// **'This date isn\'t valid.'**
  String get errInvalidDate;

  /// No description provided for @errTextTooLong.
  ///
  /// In en, this message translates to:
  /// **'This text is too long.'**
  String get errTextTooLong;

  /// No description provided for @errInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough in stock in this warehouse.'**
  String get errInsufficientStock;

  /// No description provided for @errAmountAboveBalance.
  ///
  /// In en, this message translates to:
  /// **'This is more than what is left to pay.'**
  String get errAmountAboveBalance;

  /// No description provided for @errInvalidImage.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a photo the app can read.'**
  String get errInvalidImage;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Please try again.'**
  String get errServer;

  /// No description provided for @dormantOne.
  ///
  /// In en, this message translates to:
  /// **'Dormant'**
  String get dormantOne;

  /// No description provided for @labelValue.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String labelValue(String label, String value);

  /// No description provided for @fromWarehouse.
  ///
  /// In en, this message translates to:
  /// **'From warehouse'**
  String get fromWarehouse;

  /// No description provided for @toWarehouse.
  ///
  /// In en, this message translates to:
  /// **'To warehouse'**
  String get toWarehouse;

  /// No description provided for @inThisWarehouse.
  ///
  /// In en, this message translates to:
  /// **'{count} in this warehouse'**
  String inThisWarehouse(int count);

  /// No description provided for @onlyInThisWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Only {count} in this warehouse'**
  String onlyInThisWarehouse(int count);

  /// No description provided for @countedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Counted quantity'**
  String get countedQuantity;

  /// No description provided for @correctionCounted.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get correctionCounted;

  /// No description provided for @correctionAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get correctionAdd;

  /// No description provided for @correctionRemove.
  ///
  /// In en, this message translates to:
  /// **'− Remove'**
  String get correctionRemove;

  /// No description provided for @correctionPreview.
  ///
  /// In en, this message translates to:
  /// **'Stock here: {before} → {after} ({change})'**
  String correctionPreview(int before, int after, String change);

  /// No description provided for @correctionNoChange.
  ///
  /// In en, this message translates to:
  /// **'Same as the stock: nothing to correct.'**
  String get correctionNoChange;

  /// No description provided for @correctionReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. stock count, damaged, lost'**
  String get correctionReasonHint;

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer to {warehouse}'**
  String transferTo(String warehouse);

  /// No description provided for @transferFrom.
  ///
  /// In en, this message translates to:
  /// **'Transfer from {warehouse}'**
  String transferFrom(String warehouse);

  /// No description provided for @transferRecorded.
  ///
  /// In en, this message translates to:
  /// **'Transferred · {from}: {left} · {to}: {arrived}'**
  String transferRecorded(String from, String to, int left, int arrived);

  /// No description provided for @needTwoWarehouses.
  ///
  /// In en, this message translates to:
  /// **'Add a second warehouse to transfer stock.'**
  String get needTwoWarehouses;

  /// No description provided for @errSameWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Choose two different warehouses.'**
  String get errSameWarehouse;

  /// No description provided for @stockTransferAction.
  ///
  /// In en, this message translates to:
  /// **'Stock transfer'**
  String get stockTransferAction;

  /// No description provided for @stockCorrectionAction.
  ///
  /// In en, this message translates to:
  /// **'Stock correction'**
  String get stockCorrectionAction;

  /// No description provided for @purchaseStockUsed.
  ///
  /// In en, this message translates to:
  /// **'This purchase can\'t be cancelled: some of its goods were already sold or moved, so the stock would go below zero.'**
  String get purchaseStockUsed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

class AppStrings {
  // App Name
  static const String appName = 'PayTrack';
  static const String tagline = 'PAYMENTS, PERFECTED';

  // Splash Screen
  static const String paymentsText = 'PAYMENTS, PERFECTED';

  // Login Screen
  static const String welcomeBack = 'Welcome Back';
  static const String signInSubtitle = 'Sign in to your account to continue';
  static const String emailLabel = 'Email Address';
  static const String emailHint = 'Enter your email';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter password';
  static const String forgotPassword = 'Forgot password?';
  static const String rememberMe = 'Remember me';
  static const String signInButton = 'Sign In';
  static const String orText = 'OR';
  static const String continueWithGoogle = 'Continue with Google';
  static const String continueWithApple = 'Continue with Apple';
  static const String signUpText = 'Sign Up';
  static const String dontHaveAccount = 'Don\'t have an account? ';

  // Validation Messages
  static const String emailRequired = 'Email is required';
  static const String emailInvalid = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordMinLength =
      'Password must be at least 6 characters';

  // Error Messages
  static const String loginFailed = 'Login failed. Please try again.';
  static const String networkError =
      'Network error. Please check your connection.';
  static const String unknownError = 'An unknown error occurred.';

  // Success Messages
  static const String loginSuccess = 'Login successful!';
  static const String logoutSuccess = 'Logged out successfully!';

  // Buttons
  static const String signInButtonText = 'Sign In';
  static const String cancelButton = 'Cancel';
  static const String retryButton = 'Retry';

  // Loading
  static const String loading = 'Loading...';
  static const String loggingIn = 'Logging in...';

  // Routes
  static const String loginRoute = '/login';
  static const String homeRoute = '/home';
  static const String splashRoute = '/splash';
  static const String signUpRoute = '/signup';
  static const String forgotPasswordRoute = '/forgot-password';

  // Business Setup
  static const String businessSetupTitle = 'Business Setup';

  // Receipt Screen
  static const String receiptsTitle = 'Receipts';
  static const String searchReceiptsHint = 'Search clients or receipts';
  static const String receiptPreviewTitle = 'Receipt Preview';
  static const String billedTo = 'BILLED TO';
  static const String dateLabel = 'DATE';
  static const String itemLabel = 'ITEM';
  static const String qtyLabel = 'QTY';
  static const String amountLabel = 'AMOUNT';
  static const String subtotalLabel = 'Subtotal';
  static const String taxLabel = 'Tax (8%)';
  static const String totalLabel = 'Total';
  static const String thankYouMessage = 'Thank you for your business.';
  static const String shareButton = 'Share';
  static const String downloadPdfButton = 'Download PDF';
  static const String shareAsImage = 'Share as Image';
  static const String shareAsPdf = 'Share as PDF';
  static const String saveImageToGallery = 'Save Image to Photos';
  static const String shareReceiptTitle = 'Share Receipt';
  static const String receiptImageSaved = 'Receipt image saved to your gallery';
  static const String receiptPdfSaved = 'Receipt PDF saved successfully';
  static const String receiptShareFailed = 'Could not share receipt. Please try again.';
  static const String receiptExportFailed = 'Could not export receipt. Please try again.';
  static const String galleryPermissionDenied =
      'Photo library access is required to save receipt images';
  static const String paidStatus = 'Paid';
  static const String pendingStatus = 'Pending';
  static const String receiptLabel = 'RECEIPT';

  // Settings Screen
  static const String settingsReceiptsLabel = 'Receipts';
  static const String settingsClientsLabel = 'Clients';
  static const String settingsRevenueLabel = 'Revenue';
  static const String receiptDesignTitle = 'Receipt Design';
  static const String receiptDesignSubtitle =
      'Choose a full receipt layout. Each design changes structure, not just colors.';
  static const String chooseTemplateLabel = 'CHOOSE TEMPLATE';
  static const String receiptTemplateHint = 'Header, accent & stamp colors';
  static const String showPaidStampLabel = 'Show PAID stamp';
  static const String showPaidStampHint =
      'Display a paid badge on completed receipts';
  static const String saveReceiptDesign = 'Save Receipt Design';
  static const String receiptDesignSaved = 'Receipt design saved successfully!';
  static const String receiptDesignMenuTitle = 'Receipt Design';

  // Home Screen
  static const String welcomeBackHome = 'Welcome back,';
  static const String paymentsReceivedMonth = 'Payments received · this month';
  static const String receivedLabel = 'Received';
  static const String pendingLabel = 'Pending';
  static const String thisMonth = 'This month';
  static const String awaiting = 'Awaiting';
  static const String quickActions = 'Quick actions';
  static const String newReceipt = 'New Receipt';
  static const String viewPayments = 'View Payments';
  static const String recentReceipts = 'Recent receipts';
  static const String seeAll = 'See all';

  // Bottom Navigation
  static const String navHome = 'Home';
  static const String navReceipts = 'Receipts';
  static const String navSettings = 'Settings';

  // Create Receipt
  static const String createReceiptTitle = 'Create New Receipt';
  static const String clientNameLabel = 'Client Name';
  static const String clientEmailLabel = 'Client Email';
  static const String receiptDateLabel = 'Receipt Date';
  static const String currencyLabel = 'Currency';
  static const String currencyPreferenceLabel = 'Currency Preference';
  static const String currencyConversionHint =
      'Changing currency converts all your receipt amounts using today\'s exchange rate.';
  static const String itemsLabel = 'Items';
  static const String addItem = 'Add Item';
  static const String qtyLabelShort = 'Qty';
  static const String unitPriceLabel = 'Unit Price';
  static const String itemDescriptionHint = 'e.g. Website development';
  static const String itemAmountHint = 'Amount';
  static const String previewReceipt = 'Preview';
  static const String saveReceipt = 'Save Receipt';
  static const String receiptSaved = 'Receipt saved successfully!';
  static const String amountPaidLabel = 'Amount Paid';
  static const String balanceDueLabel = 'Balance Due';
  static const String paymentLeftLabel = 'Payment Left';
  static const String noRecentReceipts = 'No receipts yet';
  static const String currencyFromBusinessHint = 'From business settings';
  static const String receiptFromBusinessHint = 'Shown on your receipt';

  // Receipt types
  static const String receiptTypeTitle = 'What type of business are you?';
  static const String receiptTypeSubtitle =
      'Choose once — change anytime in Settings';
  static const String receiptTypeMenuTitle = 'Receipt Type';
  static const String receiptTypeSaved = 'Receipt type updated';

  // Developer receipt
  static const String purposeLabel = 'Purpose / Service';
  static const String purposeHint = 'e.g. Website development, bug fixes';
  static const String totalAmountLabel = 'Total Amount';
  static const String clientCompanyLabel = 'Client / Company Name';

  // Agency receipt
  static const String projectNameLabel = 'Project Name';
  static const String projectNameHint = 'e.g. Mobile App Redesign';
  static const String projectDetailsLabel = 'Project Details';
  static const String projectDetailsHint = 'What this payment is for';
  static const String projectCostLabel = 'Project Cost';
  static const String agencyClientLabel = 'Client Company / Name';

  // Retail receipt
  static const String productLabel = 'Product';
  static const String productHint = 'Item name';
}

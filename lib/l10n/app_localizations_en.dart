// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Field Service';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get retry => 'Retry';

  @override
  String get discard => 'Discard';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get continueLabel => 'Continue';

  @override
  String get confirm => 'Confirm';

  @override
  String get search => 'Search';

  @override
  String get loading => 'Loading…';

  @override
  String get none => 'None';

  @override
  String get optional => 'Optional';

  @override
  String get required => 'Required';

  @override
  String get settings => 'Settings';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get trackingNotificationTitle =>
      'Field Service is sharing your location';

  @override
  String get trackingNotificationText =>
      'Your location is shared with your dispatcher while you work.';

  @override
  String get channelJobs => 'Jobs';

  @override
  String get channelArrival => 'Arrival';

  @override
  String get arrivalNotificationTitle => 'You arrived';

  @override
  String arrivalNotificationBody(String job) {
    return 'You are at $job. Tap to mark as arrived.';
  }

  @override
  String get arrivalDialogTitle => 'You arrived';

  @override
  String arrivalDialogBody(String job) {
    return 'You are at the location of $job. What do you want to do?';
  }

  @override
  String get markArrived => 'Mark as arrived';

  @override
  String get startWork => 'Start work';

  @override
  String get later => 'Later';

  @override
  String get sessionExpiredNotice =>
      'Your session expired. Sign in again; your pending changes are kept.';

  @override
  String get stateDraft => 'New';

  @override
  String get stateAssigned => 'Assigned';

  @override
  String get stateEnRoute => 'On the way';

  @override
  String get stateArrived => 'Arrived';

  @override
  String get stateInProgress => 'In progress';

  @override
  String get stateOnHold => 'On hold';

  @override
  String get stateCompleted => 'Completed';

  @override
  String get stateCancelled => 'Cancelled';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get myJobs => 'My jobs';

  @override
  String get tabToday => 'Today';

  @override
  String get tabUpcoming => 'Upcoming';

  @override
  String get tabOffers => 'Offers';

  @override
  String get tabHistory => 'History';

  @override
  String get searchJobs => 'Search jobs, customers, addresses';

  @override
  String get newJob => 'New job';

  @override
  String get newJobPlaceholder => 'New job (not synced yet)';

  @override
  String get notSyncedYet => 'Not synced yet';

  @override
  String get noLongerAssigned => 'No longer assigned to you';

  @override
  String get noLongerAssignedMessage =>
      'The dispatcher took this job away from you. Your pending changes are kept until you discard or send them.';

  @override
  String get emptyTodayTitle => 'Nothing planned for today';

  @override
  String get emptyTodayMessage =>
      'Pull down to refresh. New jobs from your dispatcher appear here.';

  @override
  String get emptyUpcomingTitle => 'No upcoming jobs';

  @override
  String get emptyUpcomingMessage =>
      'Jobs scheduled for later days will be listed here.';

  @override
  String get emptyOffersTitle => 'No open offers';

  @override
  String get emptyOffersMessage =>
      'Jobs you can accept from the pool or near you appear here.';

  @override
  String get emptyHistoryTitle => 'No completed jobs yet';

  @override
  String get emptyHistoryMessage =>
      'Completed jobs of the last days stay here for reference.';

  @override
  String get offerNearby => 'Near you';

  @override
  String get offerPool => 'Open to the team';

  @override
  String offerEndsAt(String time) {
    return 'Offer until $time';
  }

  @override
  String get acceptJob => 'Accept job';

  @override
  String get waitingForServer => 'Waiting for the server…';

  @override
  String get offlineRefreshHint =>
      'You are offline. Changes are saved and will be sent when the connection is back.';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String distanceMeters(String value) {
    return '$value m';
  }

  @override
  String distanceKilometers(String value) {
    return '$value km';
  }

  @override
  String durationMinutes(int count) {
    return '$count min';
  }

  @override
  String durationHours(int count) {
    return '$count h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String hoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String daysAgo(int count) {
    return '$count d ago';
  }

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String offlinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
    );
    return 'Offline · $_temp0';
  }

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to send',
      one: '1 to send',
    );
    return '$_temp0';
  }

  @override
  String get syncing => 'Syncing…';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get syncDone => 'Synced';

  @override
  String syncIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sync issues',
      one: '1 sync issue',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusTitle => 'Synchronisation';

  @override
  String get connection => 'Connection';

  @override
  String get waitingToSend => 'Waiting to be sent';

  @override
  String get lastSync => 'Last sync';

  @override
  String get never => 'Never';

  @override
  String get lastError => 'Last error';

  @override
  String get syncNow => 'Sync now';

  @override
  String get timerRunning => 'Working time · running';

  @override
  String get timerPaused => 'Paused';

  @override
  String get timerWorked => 'Worked';

  @override
  String get timerPlanned => 'Planned';

  @override
  String get timerPausedFor => 'Paused';

  @override
  String get timerKeepsRunning => 'The timer keeps running';

  @override
  String get runningEstimate => 'Running estimate';

  @override
  String get customer => 'Customer';

  @override
  String contactPerson(String name) {
    return 'Contact: $name';
  }

  @override
  String get call => 'Call';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get sms => 'SMS';

  @override
  String get email => 'Email';

  @override
  String get cannotOpenLink => 'Could not open the app for this action.';

  @override
  String get location => 'Location';

  @override
  String get navigate => 'Navigate';

  @override
  String get navigateWith => 'Navigate with';

  @override
  String get noCoordinates => 'This job has no map position.';

  @override
  String get instructions => 'Description & instructions';

  @override
  String get checklist => 'Checklist';

  @override
  String get requiredItem => 'Required';

  @override
  String get notes => 'Notes';

  @override
  String get technicianNotes => 'Technician notes';

  @override
  String get customerFeedback => 'Customer feedback';

  @override
  String get materials => 'Materials';

  @override
  String get noMaterials => 'No parts used yet';

  @override
  String get noMaterialsHint =>
      'Scan a barcode or search the catalog to add parts.';

  @override
  String get manage => 'Manage';

  @override
  String get view => 'View';

  @override
  String andMore(int count) {
    return 'and $count more';
  }

  @override
  String get materialsTotal => 'Parts total';

  @override
  String get photos => 'Photos';

  @override
  String get noPhotos => 'No photos yet';

  @override
  String get noPhotosHint =>
      'Take before and after photos as proof of the work.';

  @override
  String get signature => 'Signature';

  @override
  String get noSignature => 'Not signed yet';

  @override
  String get signatureRequiredHint =>
      'A customer signature is required to complete this job.';

  @override
  String get collect => 'Collect';

  @override
  String get redo => 'Redo';

  @override
  String get history => 'History';

  @override
  String plannedTime(String time) {
    return 'Planned: $time';
  }

  @override
  String get statusWillSync =>
      'Status saved on this phone. It will be sent when you are online.';

  @override
  String get jobNotFound => 'Job not found';

  @override
  String get jobNotFoundMessage => 'It may have been reassigned or removed.';

  @override
  String get backToJobs => 'Back to my jobs';

  @override
  String get invalidTransition =>
      'This status change is not possible right now.';

  @override
  String get completeBlocked => 'Complete the missing items first.';

  @override
  String get pauseReasonMissing =>
      'Choose a reason (and a note when required).';

  @override
  String get actionStartTravel => 'Start travel';

  @override
  String get actionArrived => 'I have arrived';

  @override
  String get actionStartWork => 'Start work';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionResume => 'Resume';

  @override
  String get actionComplete => 'Complete';

  @override
  String get actionRelease => 'Hand back';

  @override
  String get releaseTitle => 'Hand this job back?';

  @override
  String get releaseMessage =>
      'The job goes back to your dispatcher and leaves your list.';

  @override
  String get releaseConfirm => 'Hand back';

  @override
  String get pauseTitle => 'Pause work';

  @override
  String get pauseSubtitle => 'Why are you pausing?';

  @override
  String get pauseWork => 'Pause work';

  @override
  String get noteRequired => 'Note (required)';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get invoiceAndReport => 'Invoice & report';

  @override
  String get openSettings => 'Open settings';

  @override
  String get scan => 'Scan';

  @override
  String get scanPart => 'Scan a part';

  @override
  String get searchParts => 'Search parts';

  @override
  String get searchPartsHint => 'Name, code or barcode';

  @override
  String get noPartsFound => 'No parts found';

  @override
  String get noPartsFoundHint =>
      'Try another word or scan the barcode. The catalog is refreshed on every sync.';

  @override
  String partAdded(String name) {
    return 'Added: $name';
  }

  @override
  String partAddedQty(String name, String qty) {
    return '$name · quantity $qty';
  }

  @override
  String unknownBarcode(String code) {
    return 'No part with the code $code.';
  }

  @override
  String unknownBarcodeOffline(String code) {
    return 'Unknown part $code. You are offline: the code cannot be looked up on the server. Search by name instead.';
  }

  @override
  String get enterCodeManually => 'Enter a code manually';

  @override
  String get torch => 'Torch';

  @override
  String get cameraUnavailable =>
      'The camera is not available. Type the code below or search the catalog.';

  @override
  String get billable => 'Billable';

  @override
  String get consumed => 'Consumed';

  @override
  String get quantity => 'Quantity';

  @override
  String get unitPrice => 'Unit price';

  @override
  String get unit => 'unit';

  @override
  String vanStock(String qty) {
    return 'In van: $qty';
  }

  @override
  String vanStockNegative(String qty) {
    return 'Van stock would go negative (in van: $qty)';
  }

  @override
  String stockBlocked(String qty) {
    return 'Not enough in the van (available: $qty).';
  }

  @override
  String get photoBefore => 'Before';

  @override
  String get photoAfter => 'After';

  @override
  String get photoOther => 'Other';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Gallery';

  @override
  String get addCaption => 'Add a caption';

  @override
  String get captionOptional => 'Caption (optional)';

  @override
  String get photoSaved => 'Photo saved. It will upload in the background.';

  @override
  String get photoFailed => 'The photo could not be saved.';

  @override
  String get uploadWaiting => 'Waiting to upload';

  @override
  String get uploadSending => 'Uploading';

  @override
  String get uploadDone => 'Uploaded';

  @override
  String get uploadFailed => 'Upload failed';

  @override
  String get signHere => 'Sign here';

  @override
  String get signatureInstruction => 'Ask the customer to sign with a finger.';

  @override
  String get signerName => 'Name of the signer';

  @override
  String get signerNameRequired => 'Enter the name of the signer.';

  @override
  String get signatureEmpty => 'Please sign first.';

  @override
  String get signatureSaved => 'Signature saved.';

  @override
  String get saveSignature => 'Save signature';

  @override
  String get clear => 'Clear';

  @override
  String get completeJob => 'Complete job';

  @override
  String get completeBlockedTitle => 'Still missing before you can complete';

  @override
  String get completeOnlyInProgress =>
      'Start the work first: a job can only be completed while it is in progress.';

  @override
  String get readyToComplete =>
      'Everything required is done. You can complete the job.';

  @override
  String get reqSignature => 'Customer signature';

  @override
  String get reqPhotosBefore => 'Photos before the work';

  @override
  String get reqPhotosAfter => 'Photos after the work';

  @override
  String get reqChecklist => 'Required checklist items';

  @override
  String get summary => 'Summary';

  @override
  String photosBeforeAfter(int before, int after) {
    return '$before before · $after after';
  }

  @override
  String get missing => 'Missing';

  @override
  String get collected => 'Collected';

  @override
  String get estimate => 'Estimate';

  @override
  String get estimateLabor => 'Labour';

  @override
  String get estimateFees => 'Fees';

  @override
  String get estimateTotal => 'Total';

  @override
  String get jobCompleted => 'Job completed';

  @override
  String get willBeSentWhenOnline => 'Will be sent when you are online.';

  @override
  String get invoice => 'Invoice';

  @override
  String get noInvoiceYet => 'No invoice yet.';

  @override
  String get invoiceNotCreatedYet =>
      'The invoice will be created when you are online.';

  @override
  String get createInvoice => 'Create invoice';

  @override
  String get postInvoice => 'Post invoice';

  @override
  String get sendToCustomer => 'Send to customer';

  @override
  String get sendToEmail => 'Customer email';

  @override
  String get viewPdf => 'View PDF';

  @override
  String get share => 'Share';

  @override
  String get serviceReport => 'Service report';

  @override
  String get viewServiceReport => 'View service report';

  @override
  String get invoiceDraft => 'Draft';

  @override
  String get invoicePosted => 'Posted';

  @override
  String get invoicePaid => 'Paid';

  @override
  String get invoiceCancelled => 'Cancelled';

  @override
  String invoiceSentAt(String date) {
    return 'Sent $date';
  }

  @override
  String get invoiceActionCreate => 'create invoice';

  @override
  String get invoiceActionPost => 'post invoice';

  @override
  String get invoiceActionSend => 'send to customer';

  @override
  String invoiceQueuedList(String list) {
    return 'Will be done when online: $list';
  }

  @override
  String get invoiceQueued => 'Request sent to the server queue.';

  @override
  String get invoiceQueuedOffline =>
      'You are offline. This will be done as soon as you are back online.';

  @override
  String get pdfNeedsConnection =>
      'Downloading the PDF needs an internet connection.';

  @override
  String get pdfDownloadFailed => 'The PDF could not be downloaded.';

  @override
  String get cannotOpenPdf =>
      'No app found to open the PDF. Use Share instead.';

  @override
  String get newCustomer => 'New customer';

  @override
  String get existingCustomer => 'Existing';

  @override
  String get searchCustomer => 'Search customer';

  @override
  String get customerSearchOffline =>
      'You are offline: add a new customer instead.';

  @override
  String get customerRequired => 'Choose or add a customer.';

  @override
  String get customerName => 'Customer name';

  @override
  String get phone => 'Phone';

  @override
  String get street => 'Street';

  @override
  String get city => 'City';

  @override
  String get serviceType => 'Service type';

  @override
  String get serviceTypeRequired => 'Choose a service type.';

  @override
  String get description => 'Description';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locationUnavailable => 'Your position is not available.';

  @override
  String get createJob => 'Create job';

  @override
  String get jobCreatedLocally =>
      'Job saved. It will be created on the server when you are online.';

  @override
  String get invoiceDraftName => 'Draft invoice';

  @override
  String get loginSubtitle => 'Sign in with your technician account';

  @override
  String get serverAddress => 'Server address';

  @override
  String get serverAddressInvalid =>
      'Enter a valid address, e.g. https://odoo.example.com';

  @override
  String get loginField => 'Email or login';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get loginInvalid => 'Wrong login or password.';

  @override
  String get loginNotTechnician =>
      'This account is not a field service technician.';

  @override
  String get loginNetworkError =>
      'Cannot reach the server. Check the address and your connection.';

  @override
  String get loginTimeout => 'The server did not answer in time. Try again.';

  @override
  String get loginServerNotFound =>
      'This address is not a Field Service server.';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsSync => 'Synchronisation';

  @override
  String get settingsData => 'Data';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Same as phone';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get neverSynced => 'Not synced yet';

  @override
  String lastSyncAt(String date) {
    return 'Last sync: $date';
  }

  @override
  String get syncIssues => 'Sync issues';

  @override
  String waitingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to be sent',
      one: '1 change waiting to be sent',
      zero: 'Nothing waiting to be sent',
    );
    return '$_temp0';
  }

  @override
  String get tracking => 'Location tracking';

  @override
  String get trackingDiagnostics => 'Tracking diagnostics';

  @override
  String get trackingModeOff => 'Off';

  @override
  String get trackingModeOnJob => 'Only while on a job';

  @override
  String get trackingModeOnShift => 'During work hours';

  @override
  String get clearLocalData => 'Clear local data';

  @override
  String get clearLocalDataHint =>
      'Removes jobs, photos and the catalog stored on this phone';

  @override
  String get clearLocalDataConfirm =>
      'All data stored on this phone will be deleted and downloaded again. Continue?';

  @override
  String clearLocalDataBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes have not been sent to the server yet.',
      one: '1 change has not been sent to the server yet.',
    );
    return '$_temp0 Clearing now deletes them for good.';
  }

  @override
  String get clearAnyway => 'Delete anyway';

  @override
  String get localDataCleared => 'Local data cleared.';

  @override
  String get debugSection => 'Developer';

  @override
  String get simulateOffline => 'Simulate offline';

  @override
  String get simulateOfflineHint =>
      'Debug builds only: every request fails like a lost connection';

  @override
  String get about => 'About';

  @override
  String get appVersion => 'App version';

  @override
  String get server => 'Server';

  @override
  String get openSourceLicenses => 'Open source licences';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirm =>
      'Sign out and remove the data stored on this phone?';

  @override
  String signOutPendingWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes have not been sent yet.',
      one: '1 change has not been sent yet.',
    );
    return '$_temp0 Signing out deletes them. Sync first if you can.';
  }

  @override
  String get signOutAnyway => 'Sign out anyway';

  @override
  String get noSyncIssues => 'No sync issues';

  @override
  String get noSyncIssuesMessage =>
      'Everything you did on this phone was accepted by the server.';

  @override
  String get syncIssuesIntro =>
      'The server did not accept these changes. Retry them, or discard them to get the server version back.';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusConflict => 'Conflict';

  @override
  String issueRecorded(String date) {
    return 'Done on the phone at $date';
  }

  @override
  String get opTransition => 'Status change';

  @override
  String get opClaim => 'Accept job';

  @override
  String get opDecline => 'Decline job';

  @override
  String get opMaterial => 'Part';

  @override
  String get opPhoto => 'Photo';

  @override
  String get opSignature => 'Signature';

  @override
  String get opNotes => 'Notes';

  @override
  String get opChecklist => 'Checklist item';

  @override
  String get opOrderCreate => 'New job';

  @override
  String get opInvoice => 'Invoice';

  @override
  String get codeNotAssigned => 'The job is not assigned to you any more.';

  @override
  String get codeOrderClosed => 'The job is already closed.';

  @override
  String get codeInvalidTransition =>
      'This status change is not allowed from the current status.';

  @override
  String get codeMissingRequirement => 'Required items are missing.';

  @override
  String get codeAlreadyTaken => 'Another technician took this job.';

  @override
  String get codeNotAllowed => 'Not allowed.';

  @override
  String get codeNotFound => 'Not found on the server.';

  @override
  String get codeInsufficientStock => 'Not enough stock.';

  @override
  String get codeInvalidPayload => 'The server could not read this change.';

  @override
  String get codeTooManyAttempts => 'Failed too many times.';

  @override
  String get noticeAlreadyTaken =>
      'Another technician has already taken this job.';

  @override
  String get noticeOrderCreated => 'Your new job was created on the server.';

  @override
  String get noticeOrderRemoved =>
      'A job was removed from your list by the dispatcher.';

  @override
  String get noticeSyncIssue =>
      'The server did not accept a change. See Settings > Sync issues.';

  @override
  String get trackingStatus => 'Tracking';

  @override
  String get trackingRunning => 'Tracking is running';

  @override
  String get trackingStopped => 'Tracking is not running';

  @override
  String get trackingRecording =>
      'Points are stored and sent to your dispatcher';

  @override
  String get trackingGeofenceOnly =>
      'Only used to detect your arrival at the job';

  @override
  String get trackingIdleOff => 'Tracking is switched off by your company.';

  @override
  String get trackingIdleOutsideHours => 'Outside of work hours.';

  @override
  String get trackingIdleNoJob => 'Starts when you start travelling to a job.';

  @override
  String get trackingIdleNoPermission => 'Location permission is missing.';

  @override
  String get trackingIdleServiceOff =>
      'Location services are switched off on the phone.';

  @override
  String get trackingIdleSignedOut => 'Sign in to start.';

  @override
  String get trackingMode => 'Mode';

  @override
  String get workHours => 'Work hours';

  @override
  String get trackingIntervals => 'Interval (moving / still)';

  @override
  String trackingIntervalsValue(int moving, int idle) {
    return '$moving s / $idle s';
  }

  @override
  String get locationPermission => 'Location permission';

  @override
  String get accessAlways => 'Always';

  @override
  String get accessWhileInUse => 'While using the app';

  @override
  String get accessDenied => 'Denied';

  @override
  String get accessDeniedForever => 'Denied (change in phone settings)';

  @override
  String get accessServiceDisabled => 'Location services off';

  @override
  String get accessNotDetermined => 'Not asked yet';

  @override
  String get battery => 'Battery';

  @override
  String get lowBatteryMode => 'low battery mode';

  @override
  String get lastFix => 'Last position';

  @override
  String get lastPointStored => 'Last point stored';

  @override
  String get pointsQueued => 'Points waiting to be sent';

  @override
  String get lastSend => 'Last upload';

  @override
  String get sendNow => 'Send now';

  @override
  String trackingSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points sent',
      one: '1 point sent',
      zero: 'Nothing to send',
    );
    return '$_temp0';
  }

  @override
  String get enableLocation => 'Allow location access';

  @override
  String get privacy => 'Privacy';

  @override
  String get locationRationaleTitle => 'Share your location while you work';

  @override
  String get locationRationaleBody =>
      'Field Service uses your location so your dispatcher can plan jobs and so the app can notice when you arrive at a customer.';

  @override
  String get locationReasonNavigate => 'Directions and distance to every job';

  @override
  String get locationReasonArrival =>
      'Automatic arrival detection, even without internet';

  @override
  String get locationReasonDispatch => 'Jobs near you and live dispatching';

  @override
  String get locationAlwaysHint =>
      'For tracking in the background choose “Always” when the phone asks.';

  @override
  String get allowLocation => 'Allow location';

  @override
  String get notNow => 'Not now';

  @override
  String get locationDeniedMessage =>
      'Location was not allowed. You can change this later in Settings.';

  @override
  String get locationBlocked =>
      'Location is blocked for this app. Open the phone settings to allow it.';
}

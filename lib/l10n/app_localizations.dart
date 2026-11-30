import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Field Service'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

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

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @trackingNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Field Service is sharing your location'**
  String get trackingNotificationTitle;

  /// No description provided for @trackingNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Your location is shared with your dispatcher while you work.'**
  String get trackingNotificationText;

  /// No description provided for @channelJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get channelJobs;

  /// No description provided for @channelArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get channelArrival;

  /// No description provided for @arrivalNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'You arrived'**
  String get arrivalNotificationTitle;

  /// No description provided for @arrivalNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'You are at {job}. Tap to mark as arrived.'**
  String arrivalNotificationBody(String job);

  /// No description provided for @arrivalDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'You arrived'**
  String get arrivalDialogTitle;

  /// No description provided for @arrivalDialogBody.
  ///
  /// In en, this message translates to:
  /// **'You are at the location of {job}. What do you want to do?'**
  String arrivalDialogBody(String job);

  /// No description provided for @markArrived.
  ///
  /// In en, this message translates to:
  /// **'Mark as arrived'**
  String get markArrived;

  /// No description provided for @startWork.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get startWork;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @sessionExpiredNotice.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again; your pending changes are kept.'**
  String get sessionExpiredNotice;

  /// No description provided for @stateDraft.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get stateDraft;

  /// No description provided for @stateAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get stateAssigned;

  /// No description provided for @stateEnRoute.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get stateEnRoute;

  /// No description provided for @stateArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get stateArrived;

  /// No description provided for @stateInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get stateInProgress;

  /// No description provided for @stateOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get stateOnHold;

  /// No description provided for @stateCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get stateCompleted;

  /// No description provided for @stateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stateCancelled;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @myJobs.
  ///
  /// In en, this message translates to:
  /// **'My jobs'**
  String get myJobs;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tabUpcoming;

  /// No description provided for @tabOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get tabOffers;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @searchJobs.
  ///
  /// In en, this message translates to:
  /// **'Search jobs, customers, addresses'**
  String get searchJobs;

  /// No description provided for @newJob.
  ///
  /// In en, this message translates to:
  /// **'New job'**
  String get newJob;

  /// No description provided for @newJobPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'New job (not synced yet)'**
  String get newJobPlaceholder;

  /// No description provided for @notSyncedYet.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get notSyncedYet;

  /// No description provided for @noLongerAssigned.
  ///
  /// In en, this message translates to:
  /// **'No longer assigned to you'**
  String get noLongerAssigned;

  /// No description provided for @noLongerAssignedMessage.
  ///
  /// In en, this message translates to:
  /// **'The dispatcher took this job away from you. Your pending changes are kept until you discard or send them.'**
  String get noLongerAssignedMessage;

  /// No description provided for @emptyTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for today'**
  String get emptyTodayTitle;

  /// No description provided for @emptyTodayMessage.
  ///
  /// In en, this message translates to:
  /// **'Pull down to refresh. New jobs from your dispatcher appear here.'**
  String get emptyTodayMessage;

  /// No description provided for @emptyUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'No upcoming jobs'**
  String get emptyUpcomingTitle;

  /// No description provided for @emptyUpcomingMessage.
  ///
  /// In en, this message translates to:
  /// **'Jobs scheduled for later days will be listed here.'**
  String get emptyUpcomingMessage;

  /// No description provided for @emptyOffersTitle.
  ///
  /// In en, this message translates to:
  /// **'No open offers'**
  String get emptyOffersTitle;

  /// No description provided for @emptyOffersMessage.
  ///
  /// In en, this message translates to:
  /// **'Jobs you can accept from the pool or near you appear here.'**
  String get emptyOffersMessage;

  /// No description provided for @emptyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No completed jobs yet'**
  String get emptyHistoryTitle;

  /// No description provided for @emptyHistoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Completed jobs of the last days stay here for reference.'**
  String get emptyHistoryMessage;

  /// No description provided for @offerNearby.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get offerNearby;

  /// No description provided for @offerPool.
  ///
  /// In en, this message translates to:
  /// **'Open to the team'**
  String get offerPool;

  /// No description provided for @offerEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Offer until {time}'**
  String offerEndsAt(String time);

  /// No description provided for @acceptJob.
  ///
  /// In en, this message translates to:
  /// **'Accept job'**
  String get acceptJob;

  /// No description provided for @waitingForServer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the server…'**
  String get waitingForServer;

  /// No description provided for @offlineRefreshHint.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Changes are saved and will be sent when the connection is back.'**
  String get offlineRefreshHint;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @distanceMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m'**
  String distanceMeters(String value);

  /// No description provided for @distanceKilometers.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String distanceKilometers(String value);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String durationMinutes(int count);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String durationHours(int count);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String daysAgo(int count);

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @offlinePending.
  ///
  /// In en, this message translates to:
  /// **'Offline · {count, plural, =1{1 pending} other{{count} pending}}'**
  String offlinePending(int count);

  /// No description provided for @pendingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to send} other{{count} to send}}'**
  String pendingChanges(int count);

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncing;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @syncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncDone;

  /// No description provided for @syncIssuesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sync issue} other{{count} sync issues}}'**
  String syncIssuesCount(int count);

  /// No description provided for @syncStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Synchronisation'**
  String get syncStatusTitle;

  /// No description provided for @connection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connection;

  /// No description provided for @waitingToSend.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent'**
  String get waitingToSend;

  /// No description provided for @lastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get lastSync;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @lastError.
  ///
  /// In en, this message translates to:
  /// **'Last error'**
  String get lastError;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @timerRunning.
  ///
  /// In en, this message translates to:
  /// **'Working time · running'**
  String get timerRunning;

  /// No description provided for @timerPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get timerPaused;

  /// No description provided for @timerWorked.
  ///
  /// In en, this message translates to:
  /// **'Worked'**
  String get timerWorked;

  /// No description provided for @timerPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get timerPlanned;

  /// No description provided for @timerPausedFor.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get timerPausedFor;

  /// No description provided for @timerKeepsRunning.
  ///
  /// In en, this message translates to:
  /// **'The timer keeps running'**
  String get timerKeepsRunning;

  /// No description provided for @runningEstimate.
  ///
  /// In en, this message translates to:
  /// **'Running estimate'**
  String get runningEstimate;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @contactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact: {name}'**
  String contactPerson(String name);

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @sms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get sms;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @cannotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open the app for this action.'**
  String get cannotOpenLink;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigate;

  /// No description provided for @navigateWith.
  ///
  /// In en, this message translates to:
  /// **'Navigate with'**
  String get navigateWith;

  /// No description provided for @noCoordinates.
  ///
  /// In en, this message translates to:
  /// **'This job has no map position.'**
  String get noCoordinates;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Description & instructions'**
  String get instructions;

  /// No description provided for @checklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklist;

  /// No description provided for @requiredItem.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredItem;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @technicianNotes.
  ///
  /// In en, this message translates to:
  /// **'Technician notes'**
  String get technicianNotes;

  /// No description provided for @customerFeedback.
  ///
  /// In en, this message translates to:
  /// **'Customer feedback'**
  String get customerFeedback;

  /// No description provided for @materials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get materials;

  /// No description provided for @noMaterials.
  ///
  /// In en, this message translates to:
  /// **'No parts used yet'**
  String get noMaterials;

  /// No description provided for @noMaterialsHint.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode or search the catalog to add parts.'**
  String get noMaterialsHint;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @andMore.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String andMore(int count);

  /// No description provided for @materialsTotal.
  ///
  /// In en, this message translates to:
  /// **'Parts total'**
  String get materialsTotal;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @noPhotos.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get noPhotos;

  /// No description provided for @noPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Take before and after photos as proof of the work.'**
  String get noPhotosHint;

  /// No description provided for @signature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get signature;

  /// No description provided for @noSignature.
  ///
  /// In en, this message translates to:
  /// **'Not signed yet'**
  String get noSignature;

  /// No description provided for @signatureRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'A customer signature is required to complete this job.'**
  String get signatureRequiredHint;

  /// No description provided for @collect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get collect;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @plannedTime.
  ///
  /// In en, this message translates to:
  /// **'Planned: {time}'**
  String plannedTime(String time);

  /// No description provided for @statusWillSync.
  ///
  /// In en, this message translates to:
  /// **'Status saved on this phone. It will be sent when you are online.'**
  String get statusWillSync;

  /// No description provided for @jobNotFound.
  ///
  /// In en, this message translates to:
  /// **'Job not found'**
  String get jobNotFound;

  /// No description provided for @jobNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been reassigned or removed.'**
  String get jobNotFoundMessage;

  /// No description provided for @backToJobs.
  ///
  /// In en, this message translates to:
  /// **'Back to my jobs'**
  String get backToJobs;

  /// No description provided for @invalidTransition.
  ///
  /// In en, this message translates to:
  /// **'This status change is not possible right now.'**
  String get invalidTransition;

  /// No description provided for @completeBlocked.
  ///
  /// In en, this message translates to:
  /// **'Complete the missing items first.'**
  String get completeBlocked;

  /// No description provided for @pauseReasonMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason (and a note when required).'**
  String get pauseReasonMissing;

  /// No description provided for @actionStartTravel.
  ///
  /// In en, this message translates to:
  /// **'Start travel'**
  String get actionStartTravel;

  /// No description provided for @actionArrived.
  ///
  /// In en, this message translates to:
  /// **'I have arrived'**
  String get actionArrived;

  /// No description provided for @actionStartWork.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get actionStartWork;

  /// No description provided for @actionPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get actionPause;

  /// No description provided for @actionResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get actionResume;

  /// No description provided for @actionComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get actionComplete;

  /// No description provided for @actionRelease.
  ///
  /// In en, this message translates to:
  /// **'Hand back'**
  String get actionRelease;

  /// No description provided for @releaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Hand this job back?'**
  String get releaseTitle;

  /// No description provided for @releaseMessage.
  ///
  /// In en, this message translates to:
  /// **'The job goes back to your dispatcher and leaves your list.'**
  String get releaseMessage;

  /// No description provided for @releaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Hand back'**
  String get releaseConfirm;

  /// No description provided for @pauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause work'**
  String get pauseTitle;

  /// No description provided for @pauseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you pausing?'**
  String get pauseSubtitle;

  /// No description provided for @pauseWork.
  ///
  /// In en, this message translates to:
  /// **'Pause work'**
  String get pauseWork;

  /// No description provided for @noteRequired.
  ///
  /// In en, this message translates to:
  /// **'Note (required)'**
  String get noteRequired;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @invoiceAndReport.
  ///
  /// In en, this message translates to:
  /// **'Invoice & report'**
  String get invoiceAndReport;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @scanPart.
  ///
  /// In en, this message translates to:
  /// **'Scan a part'**
  String get scanPart;

  /// No description provided for @searchParts.
  ///
  /// In en, this message translates to:
  /// **'Search parts'**
  String get searchParts;

  /// No description provided for @searchPartsHint.
  ///
  /// In en, this message translates to:
  /// **'Name, code or barcode'**
  String get searchPartsHint;

  /// No description provided for @noPartsFound.
  ///
  /// In en, this message translates to:
  /// **'No parts found'**
  String get noPartsFound;

  /// No description provided for @noPartsFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Try another word or scan the barcode. The catalog is refreshed on every sync.'**
  String get noPartsFoundHint;

  /// No description provided for @partAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {name}'**
  String partAdded(String name);

  /// No description provided for @partAddedQty.
  ///
  /// In en, this message translates to:
  /// **'{name} · quantity {qty}'**
  String partAddedQty(String name, String qty);

  /// No description provided for @unknownBarcode.
  ///
  /// In en, this message translates to:
  /// **'No part with the code {code}.'**
  String unknownBarcode(String code);

  /// No description provided for @unknownBarcodeOffline.
  ///
  /// In en, this message translates to:
  /// **'Unknown part {code}. You are offline: the code cannot be looked up on the server. Search by name instead.'**
  String unknownBarcodeOffline(String code);

  /// No description provided for @enterCodeManually.
  ///
  /// In en, this message translates to:
  /// **'Enter a code manually'**
  String get enterCodeManually;

  /// No description provided for @torch.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get torch;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available. Type the code below or search the catalog.'**
  String get cameraUnavailable;

  /// No description provided for @billable.
  ///
  /// In en, this message translates to:
  /// **'Billable'**
  String get billable;

  /// No description provided for @consumed.
  ///
  /// In en, this message translates to:
  /// **'Consumed'**
  String get consumed;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'unit'**
  String get unit;

  /// No description provided for @vanStock.
  ///
  /// In en, this message translates to:
  /// **'In van: {qty}'**
  String vanStock(String qty);

  /// No description provided for @vanStockNegative.
  ///
  /// In en, this message translates to:
  /// **'Van stock would go negative (in van: {qty})'**
  String vanStockNegative(String qty);

  /// No description provided for @stockBlocked.
  ///
  /// In en, this message translates to:
  /// **'Not enough in the van (available: {qty}).'**
  String stockBlocked(String qty);

  /// No description provided for @photoBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get photoBefore;

  /// No description provided for @photoAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get photoAfter;

  /// No description provided for @photoOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get photoOther;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get chooseFromGallery;

  /// No description provided for @addCaption.
  ///
  /// In en, this message translates to:
  /// **'Add a caption'**
  String get addCaption;

  /// No description provided for @captionOptional.
  ///
  /// In en, this message translates to:
  /// **'Caption (optional)'**
  String get captionOptional;

  /// No description provided for @photoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo saved. It will upload in the background.'**
  String get photoSaved;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be saved.'**
  String get photoFailed;

  /// No description provided for @uploadWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get uploadWaiting;

  /// No description provided for @uploadSending.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get uploadSending;

  /// No description provided for @uploadDone.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploadDone;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get uploadFailed;

  /// No description provided for @signHere.
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get signHere;

  /// No description provided for @signatureInstruction.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer to sign with a finger.'**
  String get signatureInstruction;

  /// No description provided for @signerName.
  ///
  /// In en, this message translates to:
  /// **'Name of the signer'**
  String get signerName;

  /// No description provided for @signerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the name of the signer.'**
  String get signerNameRequired;

  /// No description provided for @signatureEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please sign first.'**
  String get signatureEmpty;

  /// No description provided for @signatureSaved.
  ///
  /// In en, this message translates to:
  /// **'Signature saved.'**
  String get signatureSaved;

  /// No description provided for @saveSignature.
  ///
  /// In en, this message translates to:
  /// **'Save signature'**
  String get saveSignature;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @completeJob.
  ///
  /// In en, this message translates to:
  /// **'Complete job'**
  String get completeJob;

  /// No description provided for @completeBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Still missing before you can complete'**
  String get completeBlockedTitle;

  /// No description provided for @completeOnlyInProgress.
  ///
  /// In en, this message translates to:
  /// **'Start the work first: a job can only be completed while it is in progress.'**
  String get completeOnlyInProgress;

  /// No description provided for @readyToComplete.
  ///
  /// In en, this message translates to:
  /// **'Everything required is done. You can complete the job.'**
  String get readyToComplete;

  /// No description provided for @reqSignature.
  ///
  /// In en, this message translates to:
  /// **'Customer signature'**
  String get reqSignature;

  /// No description provided for @reqPhotosBefore.
  ///
  /// In en, this message translates to:
  /// **'Photos before the work'**
  String get reqPhotosBefore;

  /// No description provided for @reqPhotosAfter.
  ///
  /// In en, this message translates to:
  /// **'Photos after the work'**
  String get reqPhotosAfter;

  /// No description provided for @reqChecklist.
  ///
  /// In en, this message translates to:
  /// **'Required checklist items'**
  String get reqChecklist;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @photosBeforeAfter.
  ///
  /// In en, this message translates to:
  /// **'{before} before · {after} after'**
  String photosBeforeAfter(int before, int after);

  /// No description provided for @missing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get missing;

  /// No description provided for @collected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected;

  /// No description provided for @estimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get estimate;

  /// No description provided for @estimateLabor.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get estimateLabor;

  /// No description provided for @estimateFees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get estimateFees;

  /// No description provided for @estimateTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get estimateTotal;

  /// No description provided for @jobCompleted.
  ///
  /// In en, this message translates to:
  /// **'Job completed'**
  String get jobCompleted;

  /// No description provided for @willBeSentWhenOnline.
  ///
  /// In en, this message translates to:
  /// **'Will be sent when you are online.'**
  String get willBeSentWhenOnline;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @noInvoiceYet.
  ///
  /// In en, this message translates to:
  /// **'No invoice yet.'**
  String get noInvoiceYet;

  /// No description provided for @invoiceNotCreatedYet.
  ///
  /// In en, this message translates to:
  /// **'The invoice will be created when you are online.'**
  String get invoiceNotCreatedYet;

  /// No description provided for @createInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get createInvoice;

  /// No description provided for @postInvoice.
  ///
  /// In en, this message translates to:
  /// **'Post invoice'**
  String get postInvoice;

  /// No description provided for @sendToCustomer.
  ///
  /// In en, this message translates to:
  /// **'Send to customer'**
  String get sendToCustomer;

  /// No description provided for @sendToEmail.
  ///
  /// In en, this message translates to:
  /// **'Customer email'**
  String get sendToEmail;

  /// No description provided for @viewPdf.
  ///
  /// In en, this message translates to:
  /// **'View PDF'**
  String get viewPdf;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @serviceReport.
  ///
  /// In en, this message translates to:
  /// **'Service report'**
  String get serviceReport;

  /// No description provided for @viewServiceReport.
  ///
  /// In en, this message translates to:
  /// **'View service report'**
  String get viewServiceReport;

  /// No description provided for @invoiceDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get invoiceDraft;

  /// No description provided for @invoicePosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get invoicePosted;

  /// No description provided for @invoicePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoicePaid;

  /// No description provided for @invoiceCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get invoiceCancelled;

  /// No description provided for @invoiceSentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String invoiceSentAt(String date);

  /// No description provided for @invoiceActionCreate.
  ///
  /// In en, this message translates to:
  /// **'create invoice'**
  String get invoiceActionCreate;

  /// No description provided for @invoiceActionPost.
  ///
  /// In en, this message translates to:
  /// **'post invoice'**
  String get invoiceActionPost;

  /// No description provided for @invoiceActionSend.
  ///
  /// In en, this message translates to:
  /// **'send to customer'**
  String get invoiceActionSend;

  /// No description provided for @invoiceQueuedList.
  ///
  /// In en, this message translates to:
  /// **'Will be done when online: {list}'**
  String invoiceQueuedList(String list);

  /// No description provided for @invoiceQueued.
  ///
  /// In en, this message translates to:
  /// **'Request sent to the server queue.'**
  String get invoiceQueued;

  /// No description provided for @invoiceQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. This will be done as soon as you are back online.'**
  String get invoiceQueuedOffline;

  /// No description provided for @pdfNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Downloading the PDF needs an internet connection.'**
  String get pdfNeedsConnection;

  /// No description provided for @pdfDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The PDF could not be downloaded.'**
  String get pdfDownloadFailed;

  /// No description provided for @cannotOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'No app found to open the PDF. Use Share instead.'**
  String get cannotOpenPdf;

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get newCustomer;

  /// No description provided for @existingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Existing'**
  String get existingCustomer;

  /// No description provided for @searchCustomer.
  ///
  /// In en, this message translates to:
  /// **'Search customer'**
  String get searchCustomer;

  /// No description provided for @customerSearchOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline: add a new customer instead.'**
  String get customerSearchOffline;

  /// No description provided for @customerRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose or add a customer.'**
  String get customerRequired;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @street.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get street;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @serviceType.
  ///
  /// In en, this message translates to:
  /// **'Service type'**
  String get serviceType;

  /// No description provided for @serviceTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a service type.'**
  String get serviceTypeRequired;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your position is not available.'**
  String get locationUnavailable;

  /// No description provided for @createJob.
  ///
  /// In en, this message translates to:
  /// **'Create job'**
  String get createJob;

  /// No description provided for @jobCreatedLocally.
  ///
  /// In en, this message translates to:
  /// **'Job saved. It will be created on the server when you are online.'**
  String get jobCreatedLocally;

  /// No description provided for @invoiceDraftName.
  ///
  /// In en, this message translates to:
  /// **'Draft invoice'**
  String get invoiceDraftName;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your technician account'**
  String get loginSubtitle;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @serverAddressInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid address, e.g. https://odoo.example.com'**
  String get serverAddressInvalid;

  /// No description provided for @loginField.
  ///
  /// In en, this message translates to:
  /// **'Email or login'**
  String get loginField;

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

  /// No description provided for @loginInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong login or password.'**
  String get loginInvalid;

  /// No description provided for @loginNotTechnician.
  ///
  /// In en, this message translates to:
  /// **'This account is not a field service technician.'**
  String get loginNotTechnician;

  /// No description provided for @loginNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check the address and your connection.'**
  String get loginNetworkError;

  /// No description provided for @loginTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer in time. Try again.'**
  String get loginTimeout;

  /// No description provided for @loginServerNotFound.
  ///
  /// In en, this message translates to:
  /// **'This address is not a Field Service server.'**
  String get loginServerNotFound;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsSync.
  ///
  /// In en, this message translates to:
  /// **'Synchronisation'**
  String get settingsSync;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get languageSystem;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @neverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get neverSynced;

  /// No description provided for @lastSyncAt.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {date}'**
  String lastSyncAt(String date);

  /// No description provided for @syncIssues.
  ///
  /// In en, this message translates to:
  /// **'Sync issues'**
  String get syncIssues;

  /// No description provided for @waitingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing waiting to be sent} =1{1 change waiting to be sent} other{{count} changes waiting to be sent}}'**
  String waitingChanges(int count);

  /// No description provided for @tracking.
  ///
  /// In en, this message translates to:
  /// **'Location tracking'**
  String get tracking;

  /// No description provided for @trackingDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Tracking diagnostics'**
  String get trackingDiagnostics;

  /// No description provided for @trackingModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get trackingModeOff;

  /// No description provided for @trackingModeOnJob.
  ///
  /// In en, this message translates to:
  /// **'Only while on a job'**
  String get trackingModeOnJob;

  /// No description provided for @trackingModeOnShift.
  ///
  /// In en, this message translates to:
  /// **'During work hours'**
  String get trackingModeOnShift;

  /// No description provided for @clearLocalData.
  ///
  /// In en, this message translates to:
  /// **'Clear local data'**
  String get clearLocalData;

  /// No description provided for @clearLocalDataHint.
  ///
  /// In en, this message translates to:
  /// **'Removes jobs, photos and the catalog stored on this phone'**
  String get clearLocalDataHint;

  /// No description provided for @clearLocalDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'All data stored on this phone will be deleted and downloaded again. Continue?'**
  String get clearLocalDataConfirm;

  /// No description provided for @clearLocalDataBlocked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change has not been sent to the server yet.} other{{count} changes have not been sent to the server yet.}} Clearing now deletes them for good.'**
  String clearLocalDataBlocked(int count);

  /// No description provided for @clearAnyway.
  ///
  /// In en, this message translates to:
  /// **'Delete anyway'**
  String get clearAnyway;

  /// No description provided for @localDataCleared.
  ///
  /// In en, this message translates to:
  /// **'Local data cleared.'**
  String get localDataCleared;

  /// No description provided for @debugSection.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get debugSection;

  /// No description provided for @simulateOffline.
  ///
  /// In en, this message translates to:
  /// **'Simulate offline'**
  String get simulateOffline;

  /// No description provided for @simulateOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Debug builds only: every request fails like a lost connection'**
  String get simulateOfflineHint;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get server;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get openSourceLicenses;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out and remove the data stored on this phone?'**
  String get signOutConfirm;

  /// No description provided for @signOutPendingWarning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change has not been sent yet.} other{{count} changes have not been sent yet.}} Signing out deletes them. Sync first if you can.'**
  String signOutPendingWarning(int count);

  /// No description provided for @signOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway'**
  String get signOutAnyway;

  /// No description provided for @noSyncIssues.
  ///
  /// In en, this message translates to:
  /// **'No sync issues'**
  String get noSyncIssues;

  /// No description provided for @noSyncIssuesMessage.
  ///
  /// In en, this message translates to:
  /// **'Everything you did on this phone was accepted by the server.'**
  String get noSyncIssuesMessage;

  /// No description provided for @syncIssuesIntro.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept these changes. Retry them, or discard them to get the server version back.'**
  String get syncIssuesIntro;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict'**
  String get statusConflict;

  /// No description provided for @issueRecorded.
  ///
  /// In en, this message translates to:
  /// **'Done on the phone at {date}'**
  String issueRecorded(String date);

  /// No description provided for @opTransition.
  ///
  /// In en, this message translates to:
  /// **'Status change'**
  String get opTransition;

  /// No description provided for @opClaim.
  ///
  /// In en, this message translates to:
  /// **'Accept job'**
  String get opClaim;

  /// No description provided for @opDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline job'**
  String get opDecline;

  /// No description provided for @opMaterial.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get opMaterial;

  /// No description provided for @opPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get opPhoto;

  /// No description provided for @opSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get opSignature;

  /// No description provided for @opNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get opNotes;

  /// No description provided for @opChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist item'**
  String get opChecklist;

  /// No description provided for @opOrderCreate.
  ///
  /// In en, this message translates to:
  /// **'New job'**
  String get opOrderCreate;

  /// No description provided for @opInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get opInvoice;

  /// No description provided for @codeNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'The job is not assigned to you any more.'**
  String get codeNotAssigned;

  /// No description provided for @codeOrderClosed.
  ///
  /// In en, this message translates to:
  /// **'The job is already closed.'**
  String get codeOrderClosed;

  /// No description provided for @codeInvalidTransition.
  ///
  /// In en, this message translates to:
  /// **'This status change is not allowed from the current status.'**
  String get codeInvalidTransition;

  /// No description provided for @codeMissingRequirement.
  ///
  /// In en, this message translates to:
  /// **'Required items are missing.'**
  String get codeMissingRequirement;

  /// No description provided for @codeAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'Another technician took this job.'**
  String get codeAlreadyTaken;

  /// No description provided for @codeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed.'**
  String get codeNotAllowed;

  /// No description provided for @codeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found on the server.'**
  String get codeNotFound;

  /// No description provided for @codeInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock.'**
  String get codeInsufficientStock;

  /// No description provided for @codeInvalidPayload.
  ///
  /// In en, this message translates to:
  /// **'The server could not read this change.'**
  String get codeInvalidPayload;

  /// No description provided for @codeTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Failed too many times.'**
  String get codeTooManyAttempts;

  /// No description provided for @noticeAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'Another technician has already taken this job.'**
  String get noticeAlreadyTaken;

  /// No description provided for @noticeOrderCreated.
  ///
  /// In en, this message translates to:
  /// **'Your new job was created on the server.'**
  String get noticeOrderCreated;

  /// No description provided for @noticeOrderRemoved.
  ///
  /// In en, this message translates to:
  /// **'A job was removed from your list by the dispatcher.'**
  String get noticeOrderRemoved;

  /// No description provided for @noticeSyncIssue.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept a change. See Settings > Sync issues.'**
  String get noticeSyncIssue;

  /// No description provided for @trackingStatus.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get trackingStatus;

  /// No description provided for @trackingRunning.
  ///
  /// In en, this message translates to:
  /// **'Tracking is running'**
  String get trackingRunning;

  /// No description provided for @trackingStopped.
  ///
  /// In en, this message translates to:
  /// **'Tracking is not running'**
  String get trackingStopped;

  /// No description provided for @trackingRecording.
  ///
  /// In en, this message translates to:
  /// **'Points are stored and sent to your dispatcher'**
  String get trackingRecording;

  /// No description provided for @trackingGeofenceOnly.
  ///
  /// In en, this message translates to:
  /// **'Only used to detect your arrival at the job'**
  String get trackingGeofenceOnly;

  /// No description provided for @trackingIdleOff.
  ///
  /// In en, this message translates to:
  /// **'Tracking is switched off by your company.'**
  String get trackingIdleOff;

  /// No description provided for @trackingIdleOutsideHours.
  ///
  /// In en, this message translates to:
  /// **'Outside of work hours.'**
  String get trackingIdleOutsideHours;

  /// No description provided for @trackingIdleNoJob.
  ///
  /// In en, this message translates to:
  /// **'Starts when you start travelling to a job.'**
  String get trackingIdleNoJob;

  /// No description provided for @trackingIdleNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission is missing.'**
  String get trackingIdleNoPermission;

  /// No description provided for @trackingIdleServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are switched off on the phone.'**
  String get trackingIdleServiceOff;

  /// No description provided for @trackingIdleSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in to start.'**
  String get trackingIdleSignedOut;

  /// No description provided for @trackingMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get trackingMode;

  /// No description provided for @workHours.
  ///
  /// In en, this message translates to:
  /// **'Work hours'**
  String get workHours;

  /// No description provided for @trackingIntervals.
  ///
  /// In en, this message translates to:
  /// **'Interval (moving / still)'**
  String get trackingIntervals;

  /// No description provided for @trackingIntervalsValue.
  ///
  /// In en, this message translates to:
  /// **'{moving} s / {idle} s'**
  String trackingIntervalsValue(int moving, int idle);

  /// No description provided for @locationPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission'**
  String get locationPermission;

  /// No description provided for @accessAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get accessAlways;

  /// No description provided for @accessWhileInUse.
  ///
  /// In en, this message translates to:
  /// **'While using the app'**
  String get accessWhileInUse;

  /// No description provided for @accessDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get accessDenied;

  /// No description provided for @accessDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Denied (change in phone settings)'**
  String get accessDeniedForever;

  /// No description provided for @accessServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services off'**
  String get accessServiceDisabled;

  /// No description provided for @accessNotDetermined.
  ///
  /// In en, this message translates to:
  /// **'Not asked yet'**
  String get accessNotDetermined;

  /// No description provided for @battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get battery;

  /// No description provided for @lowBatteryMode.
  ///
  /// In en, this message translates to:
  /// **'low battery mode'**
  String get lowBatteryMode;

  /// No description provided for @lastFix.
  ///
  /// In en, this message translates to:
  /// **'Last position'**
  String get lastFix;

  /// No description provided for @lastPointStored.
  ///
  /// In en, this message translates to:
  /// **'Last point stored'**
  String get lastPointStored;

  /// No description provided for @pointsQueued.
  ///
  /// In en, this message translates to:
  /// **'Points waiting to be sent'**
  String get pointsQueued;

  /// No description provided for @lastSend.
  ///
  /// In en, this message translates to:
  /// **'Last upload'**
  String get lastSend;

  /// No description provided for @sendNow.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get sendNow;

  /// No description provided for @trackingSent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to send} =1{1 point sent} other{{count} points sent}}'**
  String trackingSent(int count);

  /// No description provided for @enableLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location access'**
  String get enableLocation;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @locationRationaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your location while you work'**
  String get locationRationaleTitle;

  /// No description provided for @locationRationaleBody.
  ///
  /// In en, this message translates to:
  /// **'Field Service uses your location so your dispatcher can plan jobs and so the app can notice when you arrive at a customer.'**
  String get locationRationaleBody;

  /// No description provided for @locationReasonNavigate.
  ///
  /// In en, this message translates to:
  /// **'Directions and distance to every job'**
  String get locationReasonNavigate;

  /// No description provided for @locationReasonArrival.
  ///
  /// In en, this message translates to:
  /// **'Automatic arrival detection, even without internet'**
  String get locationReasonArrival;

  /// No description provided for @locationReasonDispatch.
  ///
  /// In en, this message translates to:
  /// **'Jobs near you and live dispatching'**
  String get locationReasonDispatch;

  /// No description provided for @locationAlwaysHint.
  ///
  /// In en, this message translates to:
  /// **'For tracking in the background choose “Always” when the phone asks.'**
  String get locationAlwaysHint;

  /// No description provided for @allowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get allowLocation;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @locationDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Location was not allowed. You can change this later in Settings.'**
  String get locationDeniedMessage;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for this app. Open the phone settings to allow it.'**
  String get locationBlocked;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

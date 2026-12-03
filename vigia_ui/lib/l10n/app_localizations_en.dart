// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Vigia';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get login => 'Sign in';

  @override
  String get register => 'Sign up';

  @override
  String get logout => 'Log out';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get hasAccount => 'Already have an account?';

  @override
  String get invalidCredentials => 'Invalid username or password';

  @override
  String get loginError => 'Login failed';

  @override
  String get devices => 'Devices';

  @override
  String get settings => 'Settings';

  @override
  String get home => 'Home';

  @override
  String get stage => 'Stage';

  @override
  String sheetRecord(String id) {
    return 'Record #$id';
  }

  @override
  String get noDevicesFound => 'No devices found';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get addDevice => 'Add device';

  @override
  String get scanningHint =>
      'Follow the tutorial and bring your phone close to Vigia. Scanning is already in progress.';

  @override
  String get stepPowerOnTitle => 'Turn on the device';

  @override
  String get stepPowerOnDescription =>
      'Plug Vigia into a power outlet and wait until the light indicates it is ready for setup.';

  @override
  String get stepPairTitle => 'Link to the app';

  @override
  String get stepPairDescription =>
      'Bring your phone close to Vigia to start pairing with the app.';

  @override
  String get stepWaitTitle => 'Wait for confirmation';

  @override
  String get stepWaitDescription =>
      'Wait a few seconds until setup completes successfully.';

  @override
  String get connectingTitle => 'Connecting';

  @override
  String get connectingDescription =>
      'Device found. Establishing a connection with Vigia…';

  @override
  String get registeringTitle => 'Registering device';

  @override
  String get registeringDescription =>
      'Creating the device record on the Vigia servers…';

  @override
  String get fetchingConfigTitle => 'Preparing configuration';

  @override
  String get fetchingConfigDescription =>
      'Fetching the information needed to connect Vigia…';

  @override
  String get testingNetworkTitle => 'Testing network';

  @override
  String get testingNetworkDescription =>
      'Waiting for Vigia to connect to Wi‑Fi…';

  @override
  String get connectionEstablished => 'Connection established';

  @override
  String deviceLinkedSuccess(String deviceName) {
    return '$deviceName was linked successfully.';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get connectionFailed => 'Could not connect';

  @override
  String get connectionErrorFallback =>
      'An error occurred while searching for or connecting to the device.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get devicesLoadError =>
      'It looks like we\'re experiencing technical issues.';

  @override
  String get wifiNetwork => 'Wi‑Fi network';

  @override
  String get refreshNetworks => 'Refresh networks';

  @override
  String get selectWifiHint => 'Select the network Vigia should use.';

  @override
  String get manualWifiHintIos => 'On iOS, enter the network name manually.';

  @override
  String get noNetworksFound => 'No networks found. Try refreshing the list.';

  @override
  String get selectOrEnterWifi => 'Select or enter a Wi‑Fi network.';

  @override
  String get networkPassword => 'Network password';

  @override
  String get networkPasswordRequired => 'Enter the network password';

  @override
  String get openNetworkNoPassword => 'Open network — password not required.';

  @override
  String get sendCredentials => 'Send credentials';

  @override
  String get networkSsid => 'Network name (SSID)';

  @override
  String get backToFoundNetworks => 'Back to found networks';

  @override
  String get noNetworksAvailable => 'No networks available';

  @override
  String get enterNetworkManually => 'Enter network manually';

  @override
  String get enterAnotherNetwork => 'Enter another network';

  @override
  String get signalExcellent => 'Excellent signal';

  @override
  String get signalGood => 'Good signal';

  @override
  String get signalFair => 'Fair signal';

  @override
  String get signalWeak => 'Weak signal';

  @override
  String get usernameForm => 'Full name';

  @override
  String get passwordConfirm => 'Confirm password';

  @override
  String get emailInvalid => 'The entered email address is not a valid address';

  @override
  String get passwordInvalid =>
      'The password must be at least 8 characters long';

  @override
  String get passwordConfirmationInvalid =>
      'The entered passwords do not match';

  @override
  String get userEmailAlreadyInUse =>
      'The email is already in use for another user';

  @override
  String get registerUnknownError =>
      'An error occurred while attempting to create the account';

  @override
  String get welcomeToVigia => 'Welcome to Vigia';

  @override
  String get createAccount => 'Sign up';

  @override
  String get deviceNickname => 'Name';

  @override
  String get deviceName => 'Device name';

  @override
  String get deviceRoom => 'Room';

  @override
  String get deviceIdLabel => 'Identifier';

  @override
  String get bedroom => 'Bedroom';

  @override
  String get livingRoom => 'Living room';

  @override
  String get kitchen => 'Kitchen';

  @override
  String get bathroom => 'Bathroom';

  @override
  String get office => 'Office';

  @override
  String get garage => 'Garage';

  @override
  String get backyard => 'Backyard';

  @override
  String get frontyard => 'Front yard';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get roomNotDefined => 'Room not defined';

  @override
  String get saveClips => 'Save clips';

  @override
  String get whatAreClips => 'What are clips?';

  @override
  String get whenEnabledClipsWillStoreClipsForAnalysis =>
      'When enabled, Vigia will store short video clips for later analysis of possible fall situations.';

  @override
  String get blurPeople => 'Blur people';

  @override
  String get whatIsBlur => 'What is blur?';

  @override
  String get whenEnabledPeopleAppearBlurred =>
      'When enabled, people appear blurred in the stream, clips, and thumbnail.';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get deviceUpdatedSuccess => 'Device updated successfully';

  @override
  String get deviceUpdateError => 'Could not update the device';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage => 'There are unsaved changes.';

  @override
  String get discard => 'Discard';

  @override
  String get cancel => 'Cancel';

  @override
  String get deviceUsers => 'Users';

  @override
  String get noUsersFound => 'No users found';

  @override
  String get back => 'Back';

  @override
  String get seeAllUsers => 'See all';

  @override
  String deviceUsersCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String get shareDevice => 'Share';

  @override
  String get shareLimitReached => 'User limit reached';

  @override
  String get shareDeviceInviteSubject => 'Vigia invite';

  @override
  String get shareLinkCopied =>
      'Link copied. Share it with who you want to invite.';

  @override
  String shareLinkCopiedUntil(String time) {
    return 'Link copied. Expires at $time.';
  }

  @override
  String shareLinkExpires(String time) {
    return 'Expires at $time';
  }

  @override
  String get shareLinkError => 'Could not generate the share link';

  @override
  String get deviceOwner => 'Owner';

  @override
  String get removeUserTitle => 'Remove user?';

  @override
  String removeUserMessage(String name) {
    return 'Remove $name from access to this group\'s devices?';
  }

  @override
  String get removeUserConfirm => 'Remove';

  @override
  String get leaveGroupTitle => 'Leave group?';

  @override
  String get leaveGroupMessage =>
      'You will lose access to the shared devices in this group.';

  @override
  String get leaveGroupConfirm => 'Leave';

  @override
  String get userRemovedSuccess => 'User removed successfully';

  @override
  String get leftGroupSuccess => 'You left the group';

  @override
  String get userRemoveError => 'Could not remove the user';

  @override
  String get acceptingInvite => 'Accepting invite…';

  @override
  String get inviteAcceptedSuccess =>
      'Invite accepted. Shared devices are now available.';

  @override
  String get inviteAcceptedError => 'Could not accept the invite';

  @override
  String get inviteExpired => 'This invite has expired.';

  @override
  String get inviteInvalid => 'This invite is invalid or was revoked.';

  @override
  String get inviteGroupFull => 'This group has reached the user limit.';

  @override
  String get inviteRetry => 'Try again';

  @override
  String get clips => 'Clips';

  @override
  String get viewClips => 'View clips';

  @override
  String get clipsDescription => 'Review device recordings';

  @override
  String get clipsStorageOn => 'Storage on';

  @override
  String get clipsStorageOff => 'Storage off';

  @override
  String get clipsStorageOffNotice =>
      'Clip storage is off. Turn it on in device settings to record new falls.';

  @override
  String get clipsEmpty => 'No fall clips yet.';

  @override
  String get clipsLoadError => 'Could not load clips.';

  @override
  String get clipsPlayError => 'Could not play the clip.';

  @override
  String get clipStatusReceiving => 'Receiving';

  @override
  String get clipStatusAssembling => 'Assembling';

  @override
  String get clipStatusReady => 'Ready';

  @override
  String get clipStatusFailed => 'Failed';

  @override
  String get account => 'Account';

  @override
  String get session => 'Session';

  @override
  String get profilePhone => 'Phone';

  @override
  String get changeProfilePicture => 'Change photo';

  @override
  String get profilePictureCamera => 'Open camera';

  @override
  String get profilePictureGallery => 'Open gallery';

  @override
  String get removeProfilePicture => 'Remove photo';

  @override
  String get profilePictureInvalid =>
      'Choose a JPEG, PNG, or WebP image up to 2 MB.';

  @override
  String get profilePictureError => 'Could not update the photo.';

  @override
  String get profileLoadError => 'Could not load the profile.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileEdit => 'Edit';

  @override
  String get profileFirstName => 'First name';

  @override
  String get profileLastName => 'Last name';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaved => 'Profile updated.';

  @override
  String get profileSaveError => 'Could not save the profile.';

  @override
  String get profileNameInvalid => 'Enter a first and last name.';

  @override
  String get profilePhoneInvalid => 'Enter a valid phone number.';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteHint =>
      'The account, photo, and access to devices are removed.';

  @override
  String get profileDeleteTitle => 'Delete account';

  @override
  String get profileDeleteMessage =>
      'This cannot be undone. Delete the account?';

  @override
  String get profileDeleteConfirm => 'Delete';

  @override
  String get profileDeleteError => 'Could not delete the account.';

  @override
  String get profileDeleteForbidden =>
      'The super admin cannot delete the account.';

  @override
  String get planTitle => 'Plan';

  @override
  String get planPreviewHint => 'Sample data for now. Nothing is charged.';

  @override
  String get planActive => 'Active plan';

  @override
  String planRenews(String date) {
    return 'Renews on $date';
  }

  @override
  String get planPerMonth => '/month';

  @override
  String get planStatusActive => 'Active';

  @override
  String get planPaymentMethod => 'Card';

  @override
  String planExpires(String expiry) {
    return 'Expires $expiry';
  }

  @override
  String planUsageDevices(String used, String limit) {
    return '$used of $limit devices';
  }

  @override
  String planUsageStorage(String used, String limit) {
    return '$used of $limit GB of clips';
  }

  @override
  String get planPayments => 'Payments';

  @override
  String get planInvoicePaid => 'Paid';

  @override
  String get planInvoiceScheduled => 'Scheduled';

  @override
  String get planEssential => 'Essential';

  @override
  String get planFamily => 'Family care';

  @override
  String get planHome => 'Residential';

  @override
  String get planFeatureDevice => '1 device';

  @override
  String planFeatureDevices(int count) {
    return '$count devices';
  }

  @override
  String planFeatureHistory(int days) {
    return '$days days of history';
  }

  @override
  String planFeatureStorage(int gb) {
    return '$gb GB for clips';
  }

  @override
  String get planFeatureAlerts => 'Realtime alerts';

  @override
  String get planFeatureClips => 'Fall clips';

  @override
  String get planFeaturePriority => 'Priority support';
}

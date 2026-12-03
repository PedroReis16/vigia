// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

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
    Locale('pt'),
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vigia'**
  String get appTitle;

  /// No description provided for @email.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get password;

  /// No description provided for @login.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get login;

  /// No description provided for @register.
  ///
  /// In pt, this message translates to:
  /// **'Cadastre-se'**
  String get register;

  /// No description provided for @logout.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get logout;

  /// No description provided for @noAccount.
  ///
  /// In pt, this message translates to:
  /// **'Não tem uma conta?'**
  String get noAccount;

  /// No description provided for @hasAccount.
  ///
  /// In pt, this message translates to:
  /// **'Já tem uma conta?'**
  String get hasAccount;

  /// No description provided for @invalidCredentials.
  ///
  /// In pt, this message translates to:
  /// **'Usuário ou senha inválidos'**
  String get invalidCredentials;

  /// No description provided for @loginError.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao fazer login'**
  String get loginError;

  /// No description provided for @devices.
  ///
  /// In pt, this message translates to:
  /// **'Dispositivos'**
  String get devices;

  /// No description provided for @settings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settings;

  /// No description provided for @home.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get home;

  /// No description provided for @stage.
  ///
  /// In pt, this message translates to:
  /// **'Etapa'**
  String get stage;

  /// No description provided for @sheetRecord.
  ///
  /// In pt, this message translates to:
  /// **'Ficha #{id}'**
  String sheetRecord(String id);

  /// No description provided for @noDevicesFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum dispositivo encontrado'**
  String get noDevicesFound;

  /// No description provided for @errorWithMessage.
  ///
  /// In pt, this message translates to:
  /// **'Erro: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @addDevice.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar dispositivo'**
  String get addDevice;

  /// No description provided for @scanningHint.
  ///
  /// In pt, this message translates to:
  /// **'Siga o tutorial e aproxime o celular do Vigia. A busca já está em andamento.'**
  String get scanningHint;

  /// No description provided for @stepPowerOnTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ligue o dispositivo'**
  String get stepPowerOnTitle;

  /// No description provided for @stepPowerOnDescription.
  ///
  /// In pt, this message translates to:
  /// **'Conecte o Vigia à tomada e aguarde até que a luz indique que ele está pronto para a configuração.'**
  String get stepPowerOnDescription;

  /// No description provided for @stepPairTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vincule ao aplicativo'**
  String get stepPairTitle;

  /// No description provided for @stepPairDescription.
  ///
  /// In pt, this message translates to:
  /// **'Aproxime o celular do Vigia para iniciar o vínculo com o aplicativo.'**
  String get stepPairDescription;

  /// No description provided for @stepWaitTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aguarde a confirmação'**
  String get stepWaitTitle;

  /// No description provided for @stepWaitDescription.
  ///
  /// In pt, this message translates to:
  /// **'Aguarde alguns segundos até que a configuração seja concluída com sucesso.'**
  String get stepWaitDescription;

  /// No description provided for @connectingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conectando'**
  String get connectingTitle;

  /// No description provided for @connectingDescription.
  ///
  /// In pt, this message translates to:
  /// **'Dispositivo encontrado. Estabelecendo a conexão com o Vigia…'**
  String get connectingDescription;

  /// No description provided for @registeringTitle.
  ///
  /// In pt, this message translates to:
  /// **'Registrando dispositivo'**
  String get registeringTitle;

  /// No description provided for @registeringDescription.
  ///
  /// In pt, this message translates to:
  /// **'Criando o registro do dispositivo nos servidores Vigia…'**
  String get registeringDescription;

  /// No description provided for @fetchingConfigTitle.
  ///
  /// In pt, this message translates to:
  /// **'Preparando configuração'**
  String get fetchingConfigTitle;

  /// No description provided for @fetchingConfigDescription.
  ///
  /// In pt, this message translates to:
  /// **'Obtendo as informações necessárias para conectar o Vigia…'**
  String get fetchingConfigDescription;

  /// No description provided for @testingNetworkTitle.
  ///
  /// In pt, this message translates to:
  /// **'Testando a rede'**
  String get testingNetworkTitle;

  /// No description provided for @testingNetworkDescription.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando o Vigia conectar ao Wi‑Fi…'**
  String get testingNetworkDescription;

  /// No description provided for @connectionEstablished.
  ///
  /// In pt, this message translates to:
  /// **'Conexão estabelecida'**
  String get connectionEstablished;

  /// No description provided for @deviceLinkedSuccess.
  ///
  /// In pt, this message translates to:
  /// **'{deviceName} foi vinculado com sucesso.'**
  String deviceLinkedSuccess(String deviceName);

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @connectionFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível conectar'**
  String get connectionFailed;

  /// No description provided for @connectionErrorFallback.
  ///
  /// In pt, this message translates to:
  /// **'Ocorreu um erro ao procurar ou conectar ao dispositivo.'**
  String get connectionErrorFallback;

  /// No description provided for @tryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get tryAgain;

  /// No description provided for @devicesLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Parece que estamos passando por problemas técnicos.'**
  String get devicesLoadError;

  /// No description provided for @wifiNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Rede Wi‑Fi'**
  String get wifiNetwork;

  /// No description provided for @refreshNetworks.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar redes'**
  String get refreshNetworks;

  /// No description provided for @selectWifiHint.
  ///
  /// In pt, this message translates to:
  /// **'Selecione a rede que o Vigia deve usar.'**
  String get selectWifiHint;

  /// No description provided for @manualWifiHintIos.
  ///
  /// In pt, this message translates to:
  /// **'No iOS, informe manualmente o nome da rede.'**
  String get manualWifiHintIos;

  /// No description provided for @noNetworksFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma rede encontrada. Tente atualizar a lista.'**
  String get noNetworksFound;

  /// No description provided for @selectOrEnterWifi.
  ///
  /// In pt, this message translates to:
  /// **'Selecione ou informe uma rede Wi‑Fi.'**
  String get selectOrEnterWifi;

  /// No description provided for @networkPassword.
  ///
  /// In pt, this message translates to:
  /// **'Senha da rede'**
  String get networkPassword;

  /// No description provided for @networkPasswordRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe a senha da rede'**
  String get networkPasswordRequired;

  /// No description provided for @openNetworkNoPassword.
  ///
  /// In pt, this message translates to:
  /// **'Rede aberta — senha não necessária.'**
  String get openNetworkNoPassword;

  /// No description provided for @sendCredentials.
  ///
  /// In pt, this message translates to:
  /// **'Enviar credenciais'**
  String get sendCredentials;

  /// No description provided for @networkSsid.
  ///
  /// In pt, this message translates to:
  /// **'Nome da rede (SSID)'**
  String get networkSsid;

  /// No description provided for @backToFoundNetworks.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para redes encontradas'**
  String get backToFoundNetworks;

  /// No description provided for @noNetworksAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma rede disponível'**
  String get noNetworksAvailable;

  /// No description provided for @enterNetworkManually.
  ///
  /// In pt, this message translates to:
  /// **'Informar rede manualmente'**
  String get enterNetworkManually;

  /// No description provided for @enterAnotherNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Informar outra rede'**
  String get enterAnotherNetwork;

  /// No description provided for @signalExcellent.
  ///
  /// In pt, this message translates to:
  /// **'Sinal excelente'**
  String get signalExcellent;

  /// No description provided for @signalGood.
  ///
  /// In pt, this message translates to:
  /// **'Sinal bom'**
  String get signalGood;

  /// No description provided for @signalFair.
  ///
  /// In pt, this message translates to:
  /// **'Sinal moderado'**
  String get signalFair;

  /// No description provided for @signalWeak.
  ///
  /// In pt, this message translates to:
  /// **'Sinal fraco'**
  String get signalWeak;

  /// No description provided for @usernameForm.
  ///
  /// In pt, this message translates to:
  /// **'Nome completo'**
  String get usernameForm;

  /// No description provided for @passwordConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar senha'**
  String get passwordConfirm;

  /// No description provided for @emailInvalid.
  ///
  /// In pt, this message translates to:
  /// **'O email inserido não representa um endereço válido'**
  String get emailInvalid;

  /// No description provided for @passwordInvalid.
  ///
  /// In pt, this message translates to:
  /// **'A senha deve ter pelo menos 8 caracteres'**
  String get passwordInvalid;

  /// No description provided for @passwordConfirmationInvalid.
  ///
  /// In pt, this message translates to:
  /// **'As senhas inseridas não coincidem'**
  String get passwordConfirmationInvalid;

  /// No description provided for @userEmailAlreadyInUse.
  ///
  /// In pt, this message translates to:
  /// **'O email já está sendo usado por outro usuário'**
  String get userEmailAlreadyInUse;

  /// No description provided for @registerUnknownError.
  ///
  /// In pt, this message translates to:
  /// **'Ocorreu um erro ao realizar criar conta'**
  String get registerUnknownError;

  /// No description provided for @welcomeToVigia.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao Vigia'**
  String get welcomeToVigia;

  /// No description provided for @createAccount.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get createAccount;

  /// No description provided for @deviceNickname.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get deviceNickname;

  /// No description provided for @deviceName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do dispositivo'**
  String get deviceName;

  /// No description provided for @deviceRoom.
  ///
  /// In pt, this message translates to:
  /// **'Cômodo'**
  String get deviceRoom;

  /// No description provided for @deviceIdLabel.
  ///
  /// In pt, this message translates to:
  /// **'Identificador'**
  String get deviceIdLabel;

  /// No description provided for @bedroom.
  ///
  /// In pt, this message translates to:
  /// **'Quarto'**
  String get bedroom;

  /// No description provided for @livingRoom.
  ///
  /// In pt, this message translates to:
  /// **'Sala'**
  String get livingRoom;

  /// No description provided for @kitchen.
  ///
  /// In pt, this message translates to:
  /// **'Cozinha'**
  String get kitchen;

  /// No description provided for @bathroom.
  ///
  /// In pt, this message translates to:
  /// **'Banheiro'**
  String get bathroom;

  /// No description provided for @office.
  ///
  /// In pt, this message translates to:
  /// **'Escritório'**
  String get office;

  /// No description provided for @garage.
  ///
  /// In pt, this message translates to:
  /// **'Garagem'**
  String get garage;

  /// No description provided for @backyard.
  ///
  /// In pt, this message translates to:
  /// **'Quintal'**
  String get backyard;

  /// No description provided for @frontyard.
  ///
  /// In pt, this message translates to:
  /// **'Frente'**
  String get frontyard;

  /// No description provided for @online.
  ///
  /// In pt, this message translates to:
  /// **'Ativo'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In pt, this message translates to:
  /// **'Desabilitado'**
  String get offline;

  /// No description provided for @roomNotDefined.
  ///
  /// In pt, this message translates to:
  /// **'Ambiente indefinido'**
  String get roomNotDefined;

  /// No description provided for @saveClips.
  ///
  /// In pt, this message translates to:
  /// **'Salvar clips'**
  String get saveClips;

  /// No description provided for @whatAreClips.
  ///
  /// In pt, this message translates to:
  /// **'O que são clips?'**
  String get whatAreClips;

  /// No description provided for @whenEnabledClipsWillStoreClipsForAnalysis.
  ///
  /// In pt, this message translates to:
  /// **'Quando ativo, o Vigia armazenará clips de vídeo curtos para análise posterior sobre possíveis situações de queda'**
  String get whenEnabledClipsWillStoreClipsForAnalysis;

  /// No description provided for @blurPeople.
  ///
  /// In pt, this message translates to:
  /// **'Desfocar pessoas'**
  String get blurPeople;

  /// No description provided for @whatIsBlur.
  ///
  /// In pt, this message translates to:
  /// **'O que é o desfoque?'**
  String get whatIsBlur;

  /// No description provided for @whenEnabledPeopleAppearBlurred.
  ///
  /// In pt, this message translates to:
  /// **'Quando ativo, as pessoas aparecem desfocadas no stream, nos clipes e na miniatura.'**
  String get whenEnabledPeopleAppearBlurred;

  /// No description provided for @saveChanges.
  ///
  /// In pt, this message translates to:
  /// **'Salvar alterações'**
  String get saveChanges;

  /// No description provided for @deviceUpdatedSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Dispositivo atualizado com sucesso'**
  String get deviceUpdatedSuccess;

  /// No description provided for @deviceUpdateError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível atualizar o dispositivo'**
  String get deviceUpdateError;

  /// No description provided for @discardChangesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Descartar alterações?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In pt, this message translates to:
  /// **'Existem alterações que ainda não foram salvas.'**
  String get discardChangesMessage;

  /// No description provided for @discard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get discard;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @deviceUsers.
  ///
  /// In pt, this message translates to:
  /// **'Usuários'**
  String get deviceUsers;

  /// No description provided for @noUsersFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum usuário encontrado'**
  String get noUsersFound;

  /// No description provided for @back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// No description provided for @seeAllUsers.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos'**
  String get seeAllUsers;

  /// No description provided for @deviceUsersCount.
  ///
  /// In pt, this message translates to:
  /// **'{current}/{max}'**
  String deviceUsersCount(int current, int max);

  /// No description provided for @shareDevice.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get shareDevice;

  /// No description provided for @shareLimitReached.
  ///
  /// In pt, this message translates to:
  /// **'Limite de usuários atingido'**
  String get shareLimitReached;

  /// No description provided for @shareDeviceInviteSubject.
  ///
  /// In pt, this message translates to:
  /// **'Convite para o Vigia'**
  String get shareDeviceInviteSubject;

  /// No description provided for @shareLinkCopied.
  ///
  /// In pt, this message translates to:
  /// **'Link copiado. Compartilhe com quem deseja convidar.'**
  String get shareLinkCopied;

  /// No description provided for @shareLinkCopiedUntil.
  ///
  /// In pt, this message translates to:
  /// **'Link copiado. Expira às {time}.'**
  String shareLinkCopiedUntil(String time);

  /// No description provided for @shareLinkExpires.
  ///
  /// In pt, this message translates to:
  /// **'Expira às {time}'**
  String shareLinkExpires(String time);

  /// No description provided for @shareLinkError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar o link de compartilhamento'**
  String get shareLinkError;

  /// No description provided for @deviceOwner.
  ///
  /// In pt, this message translates to:
  /// **'Proprietário'**
  String get deviceOwner;

  /// No description provided for @removeUserTitle.
  ///
  /// In pt, this message translates to:
  /// **'Remover usuário?'**
  String get removeUserTitle;

  /// No description provided for @removeUserMessage.
  ///
  /// In pt, this message translates to:
  /// **'Remover {name} do acesso aos dispositivos deste grupo?'**
  String removeUserMessage(String name);

  /// No description provided for @removeUserConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get removeUserConfirm;

  /// No description provided for @leaveGroupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair do grupo?'**
  String get leaveGroupTitle;

  /// No description provided for @leaveGroupMessage.
  ///
  /// In pt, this message translates to:
  /// **'Você perderá o acesso aos dispositivos compartilhados neste grupo.'**
  String get leaveGroupMessage;

  /// No description provided for @leaveGroupConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get leaveGroupConfirm;

  /// No description provided for @userRemovedSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Usuário removido com sucesso'**
  String get userRemovedSuccess;

  /// No description provided for @leftGroupSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu do grupo'**
  String get leftGroupSuccess;

  /// No description provided for @userRemoveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível remover o usuário'**
  String get userRemoveError;

  /// No description provided for @acceptingInvite.
  ///
  /// In pt, this message translates to:
  /// **'Aceitando convite…'**
  String get acceptingInvite;

  /// No description provided for @inviteAcceptedSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Convite aceito. Os dispositivos compartilhados já estão disponíveis.'**
  String get inviteAcceptedSuccess;

  /// No description provided for @inviteAcceptedError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível aceitar o convite'**
  String get inviteAcceptedError;

  /// No description provided for @inviteExpired.
  ///
  /// In pt, this message translates to:
  /// **'Este convite expirou.'**
  String get inviteExpired;

  /// No description provided for @inviteInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Este convite é inválido ou foi revogado.'**
  String get inviteInvalid;

  /// No description provided for @inviteGroupFull.
  ///
  /// In pt, this message translates to:
  /// **'O grupo já atingiu o limite de usuários.'**
  String get inviteGroupFull;

  /// No description provided for @inviteRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get inviteRetry;

  /// No description provided for @clips.
  ///
  /// In pt, this message translates to:
  /// **'Clips'**
  String get clips;

  /// No description provided for @viewClips.
  ///
  /// In pt, this message translates to:
  /// **'Ver clips'**
  String get viewClips;

  /// No description provided for @clipsDescription.
  ///
  /// In pt, this message translates to:
  /// **'Revise gravações do dispositivo'**
  String get clipsDescription;

  /// No description provided for @clipsStorageOn.
  ///
  /// In pt, this message translates to:
  /// **'Armazenamento ligado'**
  String get clipsStorageOn;

  /// No description provided for @clipsStorageOff.
  ///
  /// In pt, this message translates to:
  /// **'Armazenamento desligado'**
  String get clipsStorageOff;

  /// No description provided for @clipsStorageOffNotice.
  ///
  /// In pt, this message translates to:
  /// **'O armazenamento de clips está desligado. Ative em editar dispositivo para gravar novas quedas.'**
  String get clipsStorageOffNotice;

  /// No description provided for @clipsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum clipe de queda ainda.'**
  String get clipsEmpty;

  /// No description provided for @clipsLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os clips.'**
  String get clipsLoadError;

  /// No description provided for @clipsPlayError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível reproduzir o clipe.'**
  String get clipsPlayError;

  /// No description provided for @clipStatusReceiving.
  ///
  /// In pt, this message translates to:
  /// **'Recebendo'**
  String get clipStatusReceiving;

  /// No description provided for @clipStatusAssembling.
  ///
  /// In pt, this message translates to:
  /// **'Montando'**
  String get clipStatusAssembling;

  /// No description provided for @clipStatusReady.
  ///
  /// In pt, this message translates to:
  /// **'Pronto'**
  String get clipStatusReady;

  /// No description provided for @clipStatusFailed.
  ///
  /// In pt, this message translates to:
  /// **'Falhou'**
  String get clipStatusFailed;

  /// No description provided for @account.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get account;

  /// No description provided for @session.
  ///
  /// In pt, this message translates to:
  /// **'Sessão'**
  String get session;

  /// No description provided for @profilePhone.
  ///
  /// In pt, this message translates to:
  /// **'Telefone'**
  String get profilePhone;

  /// No description provided for @changeProfilePicture.
  ///
  /// In pt, this message translates to:
  /// **'Trocar foto'**
  String get changeProfilePicture;

  /// No description provided for @profilePictureCamera.
  ///
  /// In pt, this message translates to:
  /// **'Abrir câmera'**
  String get profilePictureCamera;

  /// No description provided for @profilePictureGallery.
  ///
  /// In pt, this message translates to:
  /// **'Abrir galeria'**
  String get profilePictureGallery;

  /// No description provided for @removeProfilePicture.
  ///
  /// In pt, this message translates to:
  /// **'Remover foto'**
  String get removeProfilePicture;

  /// No description provided for @profilePictureInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma imagem JPEG, PNG ou WebP de até 2 MB.'**
  String get profilePictureInvalid;

  /// No description provided for @profilePictureError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível atualizar a foto.'**
  String get profilePictureError;

  /// No description provided for @profileLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o perfil.'**
  String get profileLoadError;

  /// No description provided for @profileTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @profileEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get profileEdit;

  /// No description provided for @profileFirstName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get profileFirstName;

  /// No description provided for @profileLastName.
  ///
  /// In pt, this message translates to:
  /// **'Sobrenome'**
  String get profileLastName;

  /// No description provided for @profileSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In pt, this message translates to:
  /// **'Perfil atualizado.'**
  String get profileSaved;

  /// No description provided for @profileSaveError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar o perfil.'**
  String get profileSaveError;

  /// No description provided for @profileNameInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Informe nome e sobrenome.'**
  String get profileNameInvalid;

  /// No description provided for @profilePhoneInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Informe um telefone válido.'**
  String get profilePhoneInvalid;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In pt, this message translates to:
  /// **'Apagar conta'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteHint.
  ///
  /// In pt, this message translates to:
  /// **'A conta, a foto e o acesso aos dispositivos são removidos.'**
  String get profileDeleteHint;

  /// No description provided for @profileDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Apagar conta'**
  String get profileDeleteTitle;

  /// No description provided for @profileDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'Essa ação não pode ser desfeita. Deseja apagar a conta?'**
  String get profileDeleteMessage;

  /// No description provided for @profileDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get profileDeleteConfirm;

  /// No description provided for @profileDeleteError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível apagar a conta.'**
  String get profileDeleteError;

  /// No description provided for @profileDeleteForbidden.
  ///
  /// In pt, this message translates to:
  /// **'O super admin não pode apagar a conta.'**
  String get profileDeleteForbidden;

  /// No description provided for @planTitle.
  ///
  /// In pt, this message translates to:
  /// **'Plano'**
  String get planTitle;

  /// No description provided for @planPreviewHint.
  ///
  /// In pt, this message translates to:
  /// **'Prévia com dados de exemplo. Nenhum valor é cobrado.'**
  String get planPreviewHint;

  /// No description provided for @planActive.
  ///
  /// In pt, this message translates to:
  /// **'Plano ativo'**
  String get planActive;

  /// No description provided for @planRenews.
  ///
  /// In pt, this message translates to:
  /// **'Renova em {date}'**
  String planRenews(String date);

  /// No description provided for @planPerMonth.
  ///
  /// In pt, this message translates to:
  /// **'/mês'**
  String get planPerMonth;

  /// No description provided for @planStatusActive.
  ///
  /// In pt, this message translates to:
  /// **'Ativo'**
  String get planStatusActive;

  /// No description provided for @planPaymentMethod.
  ///
  /// In pt, this message translates to:
  /// **'Cartão'**
  String get planPaymentMethod;

  /// No description provided for @planExpires.
  ///
  /// In pt, this message translates to:
  /// **'Validade {expiry}'**
  String planExpires(String expiry);

  /// No description provided for @planUsageDevices.
  ///
  /// In pt, this message translates to:
  /// **'{used} de {limit} dispositivos'**
  String planUsageDevices(String used, String limit);

  /// No description provided for @planUsageStorage.
  ///
  /// In pt, this message translates to:
  /// **'{used} de {limit} GB de clipes'**
  String planUsageStorage(String used, String limit);

  /// No description provided for @planPayments.
  ///
  /// In pt, this message translates to:
  /// **'Pagamentos'**
  String get planPayments;

  /// No description provided for @planInvoicePaid.
  ///
  /// In pt, this message translates to:
  /// **'Pago'**
  String get planInvoicePaid;

  /// No description provided for @planInvoiceScheduled.
  ///
  /// In pt, this message translates to:
  /// **'Agendado'**
  String get planInvoiceScheduled;

  /// No description provided for @planEssential.
  ///
  /// In pt, this message translates to:
  /// **'Essencial'**
  String get planEssential;

  /// No description provided for @planFamily.
  ///
  /// In pt, this message translates to:
  /// **'Cuidado familiar'**
  String get planFamily;

  /// No description provided for @planHome.
  ///
  /// In pt, this message translates to:
  /// **'Residencial'**
  String get planHome;

  /// No description provided for @planFeatureDevice.
  ///
  /// In pt, this message translates to:
  /// **'1 dispositivo'**
  String get planFeatureDevice;

  /// No description provided for @planFeatureDevices.
  ///
  /// In pt, this message translates to:
  /// **'{count} dispositivos'**
  String planFeatureDevices(int count);

  /// No description provided for @planFeatureHistory.
  ///
  /// In pt, this message translates to:
  /// **'{days} dias de histórico'**
  String planFeatureHistory(int days);

  /// No description provided for @planFeatureStorage.
  ///
  /// In pt, this message translates to:
  /// **'{gb} GB para clipes'**
  String planFeatureStorage(int gb);

  /// No description provided for @planFeatureAlerts.
  ///
  /// In pt, this message translates to:
  /// **'Alertas em tempo real'**
  String get planFeatureAlerts;

  /// No description provided for @planFeatureClips.
  ///
  /// In pt, this message translates to:
  /// **'Clipes de queda'**
  String get planFeatureClips;

  /// No description provided for @planFeaturePriority.
  ///
  /// In pt, this message translates to:
  /// **'Suporte prioritário'**
  String get planFeaturePriority;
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
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

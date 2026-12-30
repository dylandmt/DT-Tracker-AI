// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'DT Tracker';

  @override
  String get signOutEverywhere => 'Cerrar sesión en todos los dispositivos';

  @override
  String get sessionSummary => 'Cierra todas las sesiones, incluida esta.';

  @override
  String get sessionInfo =>
      'Usa esta opción si perdiste un dispositivo o sospechas que alguien más usa tu cuenta. Tras confirmar tu identidad, tendrás que volver a iniciar sesión en todos los dispositivos, incluido este. Tu cuenta y tus vehículos se conservarán.';

  @override
  String get sessionError =>
      'No se pudo confirmar el cierre. Vuelve a intentarlo.';

  @override
  String get bioSummary =>
      'Gestiona el inicio de sesión y el desbloqueo biométrico en este dispositivo.';

  @override
  String get bioInfo =>
      'Este ajuste solo se aplica a este dispositivo. Puedes desactivarlo aquí en cualquier momento y seguir usando tu método de inicio de sesión habitual.';

  @override
  String get markEventsRead => 'Marcar todos como leídos';

  @override
  String get eventDate => 'Filtrar por fecha';

  @override
  String get clearEventResults => 'Limpiar resultados';

  @override
  String get deleteEvent => 'Eliminar alerta';

  @override
  String get deleteEventWarning =>
      'Estas alertas se eliminarán definitivamente de tu cuenta en todos tus dispositivos. No se puede deshacer.';

  @override
  String get deleteEventConfirm => 'Eliminar definitivamente';

  @override
  String get deleteEventFailed =>
      'No se pudo confirmar la eliminación completa. Cierra y revisa la lista.';

  @override
  String get eventStatus => 'Estado';

  @override
  String get eventType => 'Tipo de alerta';

  @override
  String get allEventStatuses => 'Todos los estados';

  @override
  String get activeEvents => 'Activas';

  @override
  String get unreadEvents => 'No leídas';

  @override
  String get readEvents => 'Leídas';

  @override
  String get archivedEvents => 'Archivadas';

  @override
  String get allEventTypes => 'Todos los tipos';

  @override
  String get restoreEvent => 'Restaurar';

  @override
  String get clearEventFilters => 'Quitar filtros';

  @override
  String get noMatchingEvents => 'No hay eventos con estos filtros';

  @override
  String get eventDetails => 'Ver detalles';

  @override
  String get noEventDetails => 'Sin información adicional';

  @override
  String get unreadEvent => 'Sin leer';

  @override
  String get eventsError =>
      'No se pudieron cargar los eventos. Vuelve a intentarlo.';

  @override
  String get eventUpdateError =>
      'No se pudieron actualizar los eventos. Vuelve a intentarlo.';

  @override
  String get bioAccess => 'Acceso biométrico';

  @override
  String get bioFace => 'Reconocimiento facial';

  @override
  String get bioFinger => 'Huella digital';

  @override
  String get bioSetup =>
      'Usa la biometría para iniciar sesión y volver tras 15 minutos de inactividad. Cualquier persona con biometría registrada en este dispositivo podrá acceder.';

  @override
  String get bioRegisterLogin => 'Completar registro para iniciar sesión';

  @override
  String get bioLogin => 'Entrar con biometría';

  @override
  String get bioLoginFaceId => 'Entrar con Face ID';

  @override
  String get bioLoginTouchId => 'Entrar con Touch ID';

  @override
  String get bioLoginFinger => 'Entrar con huella';

  @override
  String get bioLoginReason =>
      'Confirma tu identidad para iniciar sesión en DT Tracker.';

  @override
  String get bioLoginFailed =>
      'No se pudo iniciar sesión con biometría. Inténtalo de nuevo o usa tu correo o Google.';

  @override
  String get bioLoginRevoked =>
      'Inicia sesión con tu correo o Google y vuelve a registrar la biometría en Ajustes.';

  @override
  String get bioEnrollFirst =>
      'Configura tu huella o rostro en los ajustes del dispositivo para activar esta opción.';

  @override
  String get bioUnavailable =>
      'La biometría no está disponible en este dispositivo.';

  @override
  String get bioActivateReason =>
      'Confirma tu identidad para activar el acceso biométrico en DT Tracker.';

  @override
  String get bioChangeFailed =>
      'No se pudo cambiar el acceso biométrico. Inténtalo de nuevo.';

  @override
  String get bioWarning =>
      'La sesión se bloqueará tras 15 minutos de inactividad.';

  @override
  String get bioLocked => 'Sesión bloqueada por inactividad';

  @override
  String get bioUnlock => 'Desbloquear con biometría';

  @override
  String get bioUnlockReason =>
      'Confirma tu identidad para volver a DT Tracker.';

  @override
  String get bioFailed =>
      'No se pudo confirmar tu identidad. Inténtalo de nuevo o cierra sesión para ingresar con tu cuenta.';

  @override
  String get bioOffline =>
      'No se pudo verificar la sesión. Revisa tu conexión y vuelve a desbloquear.';

  @override
  String get all => 'Todos';

  @override
  String get settings => 'Configuracion';

  @override
  String get social => 'Social';

  @override
  String get socialSettingsSubtitle =>
      'Conecta y mantente cerca de tus amigos.';

  @override
  String get manageFriends => 'Administra tus amigos y solicitudes de amistad.';

  @override
  String get settingsSubtitle =>
      'Administra tu cuenta, seguridad y preferencias.';

  @override
  String get accountSettingsSubtitle =>
      'Administra tu informacion personal y cuenta.';

  @override
  String get securitySettingsSubtitle =>
      'Mantén segura tu cuenta y dispositivos.';

  @override
  String get appSettingsSubtitle =>
      'Personaliza tu experiencia en la aplicacion.';

  @override
  String get versionLabel => 'Version';

  @override
  String get account => 'Cuenta';

  @override
  String get tracking => 'Seguimiento';

  @override
  String get app => 'Aplicacion';

  @override
  String get language => 'Idioma';

  @override
  String get languageSubtitle => 'Elige el idioma de la aplicacion';

  @override
  String get systemDefault => 'Predeterminado del sistema';

  @override
  String get english => 'Ingles';

  @override
  String get spanish => 'Espanol';

  @override
  String get profile => 'Perfil';

  @override
  String get editProfileInformation => 'Edita la informacion de tu perfil';

  @override
  String get trackerEvents => 'Eventos del rastreador';

  @override
  String get viewTrackerActivity =>
      'Ve la actividad de geocercas y rastreadores';

  @override
  String get speedAlerts => 'Alertas de velocidad';

  @override
  String get configureSpeedAlerts => 'Configura alertas de limite de velocidad';

  @override
  String get speedAlertsComingSoon =>
      'Las alertas de velocidad estaran disponibles pronto';

  @override
  String get geofenceAlerts => 'Alertas de geocerca';

  @override
  String get geofenceAlertsDescription =>
      'Crea eventos cuando los vehiculos entren o salgan de zonas';

  @override
  String get emailAlerts => 'Alertas por correo';

  @override
  String get emailAlertsDescription =>
      'Recibe alertas del rastreador y geocercas por correo';

  @override
  String get geofences => 'Geocercas';

  @override
  String get manageGeofenceZones => 'Administra las zonas de geocerca';

  @override
  String get about => 'Acerca de';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyPolicyDescription =>
      'Consulta cómo DT Tracker trata tus datos';

  @override
  String get privacyPolicyOpenFailed =>
      'No se pudo abrir la política de privacidad.';

  @override
  String get helpAndSupport => 'Ayuda y soporte';

  @override
  String get getHelpWithApp => 'Obten ayuda con la aplicacion';

  @override
  String get helpComingSoon =>
      'La ayuda y el soporte estaran disponibles pronto';

  @override
  String get signOut => 'Cerrar sesion';

  @override
  String get signOutConfirmation => 'Seguro que quieres cerrar sesion?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountDescription =>
      'Revisa las consecuencias permanentes antes de eliminarla';

  @override
  String get deleteAccountConfirmationTitle => '¿Eliminar cuenta?';

  @override
  String get deleteAccountConfirmation =>
      'Esta acción es permanente y no se puede deshacer. Se eliminará tu cuenta de DT Tracker.';

  @override
  String get deleteAccountIntro =>
      'Eliminar tu cuenta de DT Tracker es permanente. Revisa lo que sucederá antes de continuar.';

  @override
  String get deleteAccountConsequencesTitle =>
      '¿Qué sucede al eliminar tu cuenta?';

  @override
  String get deleteAccountAccessConsequence =>
      'Tu cuenta dejará de estar disponible y perderás el acceso a DT Tracker con ella.';

  @override
  String get deleteAccountServerConsequence =>
      'El servidor procesará de forma permanente la eliminación de tu cuenta.';

  @override
  String get deleteAccountIrreversibleConsequence =>
      'Esta acción no se puede deshacer.';

  @override
  String get statistics => 'Estadisticas';

  @override
  String get day => 'Dia';

  @override
  String get week => 'Semana';

  @override
  String get vehicle => 'Vehiculo';

  @override
  String get statisticsLoadError => 'No se pudieron cargar las estadisticas.';

  @override
  String get vehicleWithoutTrackerStatistics =>
      'Este vehiculo no tiene un rastreador vinculado.';

  @override
  String get addVehicleForStatistics =>
      'Agrega un vehiculo para ver estadisticas.';

  @override
  String get kmDriven => 'KM RECORRIDOS';

  @override
  String get totalDistance => 'Distancia total';

  @override
  String get dailyAverage => 'Promedio diario';

  @override
  String get averageSpeed => 'Velocidad promedio';

  @override
  String get maximumSpeed => 'Velocidad maxima';

  @override
  String get movingTime => 'Tiempo en movimiento';

  @override
  String get retry => 'Reintentar';

  @override
  String get selectUpToSevenDays => 'Selecciona hasta 7 dias';

  @override
  String get statisticsRangeMaximum => 'El rango maximo es de 7 dias.';

  @override
  String get speedDuringDay => 'Velocidad durante el dia';

  @override
  String get noSpeedRecords => 'Sin registros de velocidad.';

  @override
  String get deletingAccount => 'Eliminando cuenta...';

  @override
  String get user => 'Usuario';

  @override
  String get aboutDescription =>
      'Aplicacion de seguimiento GPS de vehiculos en tiempo real con geocercas y alertas.';

  @override
  String get vehicles => 'Vehiculos';

  @override
  String get map => 'Mapa';

  @override
  String get myVehicles => 'Mis vehiculos';

  @override
  String get myVehiclesSubtitle =>
      'Administra tus vehiculos y rastreadores vinculados';

  @override
  String get searchVehicles => 'Buscar vehiculos';

  @override
  String get addVehicle => 'Agregar vehiculo';

  @override
  String get addVehicleSubtitle =>
      'Agrega la informacion esencial de tu vehiculo';

  @override
  String get editVehicleSubtitle =>
      'Mantén actualizada la informacion de tu vehiculo';

  @override
  String get vehicleDeleted => 'Vehiculo eliminado correctamente';

  @override
  String get events => 'Eventos';

  @override
  String get noTrackerEvents => 'Aun no hay eventos del rastreador';

  @override
  String get archiveEvent => 'Archivar evento';

  @override
  String get total => 'Total';

  @override
  String get online => 'En línea';

  @override
  String get moving => 'En movimiento';

  @override
  String get dateFormat => 'd MMM y';

  @override
  String get dateTimeFormat => 'd MMM y HH:mm';

  @override
  String get justNow => 'Ahora';

  @override
  String get vehicleImmobilized => 'Vehiculo inmovilizado';

  @override
  String get vehicleActive => 'Vehiculo activo';

  @override
  String get activateVehicle => 'Activar vehiculo';

  @override
  String get immobilizeVehicle => 'Inmovilizar vehiculo';

  @override
  String get confirmingVehicleState => 'Confirmando cambio de estado...';

  @override
  String get vehicleStateConfirmed => 'Estado confirmado por el vehiculo';

  @override
  String get enterPinToImmobilizeVehicle =>
      'Ingresa tu PIN para inmovilizar el vehiculo.';

  @override
  String get enterPinToActivateVehicle =>
      'Ingresa tu PIN para activar el vehiculo.';

  @override
  String get unableToChangeVehicleState => 'No se pudo cambiar el estado';

  @override
  String get subscriptionActive => 'Activa';

  @override
  String get subscriptionExpiring => 'Por vencer';

  @override
  String get subscriptionPending => 'Pendiente';

  @override
  String get subscriptionGrace => 'Período de gracia';

  @override
  String get subscriptionExpired => 'Vencida';

  @override
  String get subscriptionSuspended => 'Suspendida';

  @override
  String get subscriptionBlocked => 'Bloqueada';

  @override
  String get subscriptionUnknown => 'Datos de suscripción no disponibles';

  @override
  String subscriptionPeriod(Object fromDate, Object toDate) {
    return 'Vigencia del $fromDate al $toDate';
  }

  @override
  String subscriptionGraceEnd(Object date) {
    return 'Fin del período de gracia el $date';
  }

  @override
  String subscriptionRemaining(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días',
      one: 'Queda 1 día',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionToday => 'Queda menos de un día';

  @override
  String get vehiclePlan => 'Plan';

  @override
  String get planEssential => 'Essential';

  @override
  String get planProtect => 'Protect';

  @override
  String get planTotal => 'Total';

  @override
  String geofenceLimitReached(String vehicleName, int limit) {
    return '$vehicleName alcanzo su limite de $limit geocercas.';
  }

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return 'hace $_temp0';
  }

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return 'hace $_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return 'hace $_temp0';
  }

  @override
  String timeAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
    );
    return 'hace $_temp0';
  }

  @override
  String timeAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
    );
    return 'hace $_temp0';
  }

  @override
  String speedKilometersPerHour(String speed) {
    return '$speed km/h';
  }

  @override
  String distanceKilometers(String distance) {
    return '$distance km';
  }

  @override
  String distanceMeters(String distance) {
    return '$distance m';
  }

  @override
  String get speed => 'Velocidad';

  @override
  String get trackerResting => 'Reposo estimado';

  @override
  String get trackerDelayed => 'Señal demorada';

  @override
  String get trackerAuthentication => 'Última autenticación';

  @override
  String get trackerHeartbeat => 'Último pulso';

  @override
  String get trackerContact => 'Última comunicación';

  @override
  String get trackerPosition => 'Última ubicación';

  @override
  String get trackerExternalVolts => 'Alimentación externa';

  @override
  String get trackerSatellites => 'Satélites';

  @override
  String get trackerGsm => 'Señal celular';

  @override
  String get trackerMileageKm => 'Distancia del rastreador';

  @override
  String get trackerAltitudeMeters => 'Altitud';

  @override
  String get trackerHeadingDegrees => 'Rumbo';

  @override
  String get battery => 'Bateria';

  @override
  String get updated => 'Actualizado';

  @override
  String get history => 'Historial';

  @override
  String get navigate => 'Navegar';

  @override
  String get idle => 'Inactivo';

  @override
  String get offline => 'Sin conexión';

  @override
  String vehicleSummary(int total, int online) {
    return '$total en total - $online en linea';
  }

  @override
  String get noVehiclesWithTrackers => 'No hay vehiculos con rastreadores';

  @override
  String get noTripDataForDate => 'No hay datos de viaje para esta fecha';

  @override
  String get locationServicesEnabled => 'Servicios de ubicacion activados';

  @override
  String get locationPermissionDenied => 'Permiso de ubicacion denegado';

  @override
  String get tripReplay => 'Repeticion del viaje';

  @override
  String get realTimeGpsTracking => 'Seguimiento GPS en tiempo real';

  @override
  String get noGpsTracker => 'Sin rastreador GPS';

  @override
  String get linkGpsTrackerToTrack =>
      'Vincula un rastreador GPS para activar el seguimiento en tiempo real';

  @override
  String get gpsTrackerLinked => 'Rastreador GPS vinculado';

  @override
  String get lastUpdate => 'Ultima actualizacion';

  @override
  String get noVehiclesYet => 'Aun no hay vehiculos';

  @override
  String get addFirstVehicle =>
      'Agrega tu primer vehiculo para comenzar a rastrear su ubicacion y recibir actualizaciones en tiempo real.';

  @override
  String get welcomeBack => 'Bienvenido de nuevo';

  @override
  String get signInToContinueTracking =>
      'Inicia sesion para continuar el seguimiento';

  @override
  String get forgotPassword => 'Olvidaste tu contrasena?';

  @override
  String get signIn => 'Iniciar sesion';

  @override
  String get dontHaveAccount => 'No tienes una cuenta?';

  @override
  String get signUp => 'Registrarse';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get signUpToStartTracking => 'Registrate para comenzar el seguimiento';

  @override
  String get confirmPassword => 'Confirmar contrasena';

  @override
  String get confirmYourPassword => 'Confirma tu contrasena';

  @override
  String get alreadyHaveAccount => 'Ya tienes una cuenta?';

  @override
  String get resetPassword => 'Restablecer contrasena';

  @override
  String get resetPasswordInstructions =>
      'Ingresa tu correo para recibir un enlace de restablecimiento';

  @override
  String get sendResetLink => 'Enviar enlace';

  @override
  String get backToSignIn => 'Volver a iniciar sesion';

  @override
  String get checkYourEmail => 'Revisa tu correo';

  @override
  String get passwordResetSentTo =>
      'Si hay una cuenta asociada, recibirás un enlace en';

  @override
  String get resetPasswordInboxInstructions =>
      'Revisa tu bandeja de entrada y sigue el enlace para restablecer tu contrasena.';

  @override
  String get checkSpamFolder =>
      'Si no ves el correo, revisa la carpeta de spam.';

  @override
  String get resendEmail => 'Reenviar correo';

  @override
  String get email => 'Correo electronico';

  @override
  String get enterYourEmail => 'Ingresa tu correo';

  @override
  String get password => 'Contrasena';

  @override
  String get enterYourPassword => 'Ingresa tu contrasena';

  @override
  String get fullName => 'Nombre completo';

  @override
  String get enterYourFullName => 'Ingresa tu nombre completo';

  @override
  String get profileUpdated => 'Perfil actualizado';

  @override
  String get cameraPermissionDenied => 'Permiso de camara denegado';

  @override
  String get unableToSelectProfilePhoto =>
      'No se pudo seleccionar la foto de perfil';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get chooseFromGallery => 'Elegir de la galeria';

  @override
  String get changeProfilePhoto => 'Cambiar foto de perfil';

  @override
  String get emailCannotBeChanged => 'Tu correo no se puede cambiar aqui.';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get pinLookupFailed =>
      'No se pudo comprobar el PIN. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get setupPermissions => 'Permisos opcionales';

  @override
  String get whyWeAsk => '¿Por qué los pedimos?';

  @override
  String get permissionsIntro =>
      'Puedes consultar tus vehículos sin dar estos permisos. Cámbialos cuando quieras en Ajustes.';

  @override
  String get locationWhileUsingApp => 'Ubicación al usar la app';

  @override
  String get locationTrackingRequired => 'Centra el mapa en tu posición.';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get notificationsRequired => 'Recibe alertas sobre tus vehículos.';

  @override
  String get requestAll => 'Solicitar todos';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get refresh => 'Actualizar';

  @override
  String get whyWeNeedThese => '¿Para qué sirven estos permisos?';

  @override
  String get permissionsExplanation =>
      'La ubicación del teléfono permite mostrar tu posición en el mapa. Las notificaciones te avisan de eventos del rastreador. Ambas son opcionales.';

  @override
  String get ok => 'Aceptar';

  @override
  String get granted => 'Concedido';

  @override
  String get requiresSettings => 'Requiere configuracion';

  @override
  String get denied => 'Denegado';

  @override
  String get allow => 'Permitir';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get locationServices => 'Ubicación del teléfono';

  @override
  String get locationServicesRequired =>
      'Actívalos para ver tu posición en el mapa.';

  @override
  String get on => 'Activado';

  @override
  String get off => 'Desactivado';

  @override
  String get editGeofence => 'Editar geocerca';

  @override
  String get addGeofence => 'Agregar geocerca';

  @override
  String get geofenceUpdated => 'Geocerca actualizada';

  @override
  String get geofenceCreated => 'Geocerca creada';

  @override
  String get name => 'Nombre';

  @override
  String get radiusMeters => 'Radio (metros)';

  @override
  String get center => 'Centro';

  @override
  String get tapMapToSetCenter => 'Toca el mapa para establecer el centro.';

  @override
  String get trackerEvaluationDelay =>
      'Los cambios pueden tardar hasta un minuto en afectar la evaluacion del rastreador.';

  @override
  String get noLinkedVehicles =>
      'No hay vehiculos vinculados disponibles. Primero vincula un rastreador a un vehiculo.';

  @override
  String get triggerOnEnter => 'Activar al entrar';

  @override
  String get triggerOnExit => 'Activar al salir';

  @override
  String get active => 'Activo';

  @override
  String get createGeofence => 'Crear geocerca';

  @override
  String get selectLinkedVehicle => 'Selecciona al menos un vehiculo vinculado';

  @override
  String get enableGeofenceTrigger =>
      'Activa un disparador de entrada o salida';

  @override
  String get noGeofencesYet => 'Aun no hay geocercas';

  @override
  String get createZoneToMonitor =>
      'Crea una zona para monitorear vehiculos vinculados.';

  @override
  String get deleteGeofence => 'Eliminar geocerca?';

  @override
  String deleteNamedGeofence(String name) {
    return 'Eliminar \"$name\"?';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String geofenceVehicleSummary(String radius, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 's',
      one: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 's',
      one: '',
    );
    return '$radius m | $count vehiculo$_temp0 vinculado$_temp1';
  }

  @override
  String get editVehicle => 'Editar vehiculo';

  @override
  String get vehicleDetails => 'Detalles del vehiculo';

  @override
  String get vehicleNotFound => 'Vehiculo no encontrado';

  @override
  String get color => 'Color';

  @override
  String get added => 'Agregado';

  @override
  String get trackerLinkedSuccessfully => 'Rastreador vinculado correctamente';

  @override
  String get trackerUnlinkedSuccessfully =>
      'Rastreador desvinculado correctamente';

  @override
  String get unlinkTracker => 'Desvincular rastreador';

  @override
  String get unlinkTrackerConfirmation =>
      'Seguro que quieres desvincular el rastreador GPS de este vehiculo? El rastreador estara disponible para vincularse a otro vehiculo.';

  @override
  String get unlink => 'Desvincular';

  @override
  String get vehicleUpdatedSuccessfully => 'Vehiculo actualizado correctamente';

  @override
  String get vehicleCreatedSuccessfully => 'Vehiculo creado correctamente';

  @override
  String get addImagesAfterVehicle =>
      'Puedes agregar imagenes despues de crear el vehiculo.';

  @override
  String get addPhotosAfterVehicle =>
      'Puedes agregar fotos despues de crear el vehiculo.';

  @override
  String get createVehicle => 'Crear vehiculo';

  @override
  String get requiredInformation => 'Informacion obligatoria';

  @override
  String get vehicleDetailsOptional => 'Detalles del vehiculo (opcional)';

  @override
  String get vehicleName => 'Nombre del vehiculo *';

  @override
  String get vehicleNameHint => 'p. ej., Mi auto';

  @override
  String get plateNumber => 'Numero de placa *';

  @override
  String get plateNumberHint => 'p. ej., ABC-123';

  @override
  String get brand => 'Marca';

  @override
  String get brandHint => 'p. ej., Toyota';

  @override
  String get model => 'Modelo';

  @override
  String get modelHint => 'p. ej., Corolla';

  @override
  String get year => 'Ano';

  @override
  String get yearHint => 'p. ej., 2020';

  @override
  String get photos => 'Fotos';

  @override
  String get add => 'Agregar';

  @override
  String get takePhotoTitle => 'Tomar foto';

  @override
  String get cameraAccessRequired => 'Se requiere acceso a la camara';

  @override
  String get photoLibraryAccessRequired => 'Se requiere acceso a la galeria';

  @override
  String enablePhotoPermission(String permission) {
    return 'Activa el acceso a $permission en Configuracion para agregar fotos.';
  }

  @override
  String get photoLibrary => 'Galeria';

  @override
  String get photosPermissionDenied => 'Permiso de fotos denegado';

  @override
  String failedToPickImage(String error) {
    return 'No se pudo seleccionar la imagen: $error';
  }

  @override
  String get deleteVehicle => 'Eliminar vehiculo';

  @override
  String deleteVehicleConfirmation(String name) {
    return 'Seguro que quieres eliminar \"$name\"?';
  }

  @override
  String unlinkTrackerOnDelete(String trackerId) {
    return 'El rastreador ($trackerId) se desvinculara y estara disponible para otro vehiculo.';
  }

  @override
  String get cannotUndo => 'Esta accion no se puede deshacer.';

  @override
  String get linkGpsTracker => 'Vincular rastreador GPS';

  @override
  String get howToLinkTracker => 'Como vincular un rastreador';

  @override
  String get linkTrackerInstructions =>
      '1. Busca el numero IMEI en tu rastreador GPS\n2. Ingresa el IMEI de 15 digitos\n3. Verifica la informacion del rastreador\n4. Confirma para vincularlo';

  @override
  String get imeiNumber => 'Numero IMEI';

  @override
  String get enterImei => 'Ingresa el IMEI de 15 digitos';

  @override
  String get imeiRequired => 'Ingresa el numero IMEI';

  @override
  String get imeiLength => 'El IMEI debe tener 15 digitos';

  @override
  String get verifyTracker => 'Verificar rastreador';

  @override
  String get trackerNotFound => 'No se encontro el rastreador o ya esta en uso';

  @override
  String get trackerFound => 'Rastreador encontrado';

  @override
  String get provider => 'Proveedor';

  @override
  String get linkTrackerToVehicle => 'Vincular rastreador al vehiculo';

  @override
  String get imeiHelp =>
      'El IMEI suele encontrarse en una etiqueta del dispositivo o en su documentacion. El escaneo de codigos QR estara disponible pronto.';

  @override
  String get mapType => 'Tipo de mapa';

  @override
  String get hideTraffic => 'Ocultar trafico';

  @override
  String get showTraffic => 'Mostrar trafico';

  @override
  String get zoomIn => 'Acercar';

  @override
  String get zoomOut => 'Alejar';

  @override
  String get myLocation => 'Mi ubicacion';

  @override
  String get fitAllVehicles => 'Ajustar todos los vehiculos';

  @override
  String get normal => 'Normal';

  @override
  String get satellite => 'Satelite';

  @override
  String get terrain => 'Terreno';

  @override
  String get hybrid => 'Hibrido';

  @override
  String get playbackSpeed => 'Velocidad de reproduccion';

  @override
  String speedMultiplier(String speed) {
    return 'Velocidad ${speed}x';
  }

  @override
  String get closeReplay => 'Cerrar repeticion';

  @override
  String get pauseReplay => 'Pausar repeticion';

  @override
  String get playReplay => 'Reproducir repeticion';

  @override
  String get restartReplay => 'Reiniciar repeticion';

  @override
  String get locationPermissionRequired => 'Se requiere permiso de ubicacion';

  @override
  String get locationPermissionPermanentlyDenied =>
      'El permiso de ubicacion esta denegado permanentemente. Activalo en la configuracion de la aplicacion para usar esta funcion.';

  @override
  String get enableLocationServices => 'Activar servicios de ubicacion';

  @override
  String get locationServicesTurnedOff =>
      'Los servicios de ubicacion estan desactivados.\n\nActivalos en la configuracion del sistema para usar Mi ubicacion y actualizaciones en tiempo real.';

  @override
  String get locationServicesOffBanner =>
      'Los servicios de ubicacion estan desactivados. Activalos para un seguimiento preciso.';

  @override
  String get enable => 'Activar';

  @override
  String get dismiss => 'Descartar';

  @override
  String openingNavigation(String name) {
    return 'Abriendo navegacion a $name...';
  }

  @override
  String get pageNotFound => 'Pagina no encontrada';

  @override
  String get goHome => 'Ir al inicio';

  @override
  String get grantPermission => 'Conceder permiso';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get cameraAccessDescription =>
      'Permite el acceso a la camara para tomar fotos de tu vehiculo.';

  @override
  String get photoLibraryAccessDescription =>
      'Permite el acceso a la galeria para seleccionar imagenes de tu vehiculo.';

  @override
  String get locationAccessDescription =>
      'Permite el acceso a la ubicacion para rastrear tu vehiculo.';

  @override
  String get backgroundLocationDescription =>
      'Permite el acceso a la ubicacion en segundo plano para seguimiento continuo.';

  @override
  String get notificationsDescription =>
      'Activa las notificaciones para recibir alertas sobre tus vehiculos.';

  @override
  String get storageAccessDescription =>
      'Permite el acceso al almacenamiento para guardar imagenes de vehiculos.';

  @override
  String get backgroundLocationRequired =>
      'Se requiere ubicacion en segundo plano';

  @override
  String get notificationsDisabled => 'Notificaciones desactivadas';

  @override
  String get storageAccessRequired => 'Se requiere acceso al almacenamiento';

  @override
  String get cameraAccessShort => 'Se requiere acceso a la camara';

  @override
  String get photoLibraryAccessShort => 'Se requiere acceso a la galeria';

  @override
  String get locationAccessShort => 'Se requiere acceso a la ubicacion';

  @override
  String get notificationsDisabledShort =>
      'Las notificaciones estan desactivadas';

  @override
  String get storageAccessShort => 'Se requiere acceso al almacenamiento';

  @override
  String get firstName => 'Nombre';

  @override
  String get enterYourFirstName => 'Ingresa tu nombre';

  @override
  String get lastName => 'Apellido paterno';

  @override
  String get enterYourLastName => 'Ingresa tu apellido paterno';

  @override
  String get secondLastName => 'Apellido materno';

  @override
  String get enterYourSecondLastName => 'Ingresa tu apellido materno';

  @override
  String get gender => 'Género';

  @override
  String get birthDate => 'Fecha de nacimiento';

  @override
  String get male => 'Masculino';

  @override
  String get female => 'Femenino';

  @override
  String get other => 'Otro';

  @override
  String get preferNotToSay => 'Prefiero no decirlo';

  @override
  String get selectGender => 'Selecciona tu género';

  @override
  String get selectBirthDate => 'Selecciona tu fecha de nacimiento';

  @override
  String get trips => 'Viajes';

  @override
  String get tripHistory => 'Historial de viajes';

  @override
  String get noTripsYet => 'Aun no hay viajes completados';

  @override
  String get startTrip => 'Iniciar viaje';

  @override
  String get endTrip => 'Finalizar viaje';

  @override
  String get activeTrip => 'Viaje activo';

  @override
  String get selectVehicleToStartTrip =>
      'Selecciona un vehiculo vinculado para iniciar un viaje.';

  @override
  String get start => 'Iniciar';

  @override
  String get tracker => 'Rastreador';

  @override
  String get tripDetails => 'Detalles del viaje';

  @override
  String get distance => 'Distancia';

  @override
  String get duration => 'Duracion';

  @override
  String get maxSpeed => 'Velocidad maxima';

  @override
  String get points => 'Puntos';

  @override
  String get theme => 'Tema';

  @override
  String get lightTheme => 'Claro';

  @override
  String get darkTheme => 'Oscuro';

  @override
  String get loadingTripHistory => 'Cargando historial de ruta...';

  @override
  String get colorWhite => 'Blanco';

  @override
  String get colorBlack => 'Negro';

  @override
  String get colorSilver => 'Plateado';

  @override
  String get colorGray => 'Gris';

  @override
  String get colorRed => 'Rojo';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorYellow => 'Amarillo';

  @override
  String get colorOrange => 'Naranja';

  @override
  String get colorBrown => 'Marron';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorGold => 'Dorado';

  @override
  String get vehicleYear => 'Año';

  @override
  String get geofenceEnterEventTitle => 'Entrada a geocerca';

  @override
  String geofenceEnterEventMessage(String vehicleName, String geofenceName) {
    return 'Tu vehículo $vehicleName ha entrado a $geofenceName.';
  }

  @override
  String geofenceEnterEventMessageWithoutGeofence(String vehicleName) {
    return 'Tu vehículo $vehicleName ha entrado a una geocerca.';
  }

  @override
  String get geofenceExitEventTitle => 'Salida de geocerca';

  @override
  String geofenceExitEventMessage(String vehicleName, String geofenceName) {
    return 'Tu vehículo $vehicleName ha salido de $geofenceName.';
  }

  @override
  String geofenceExitEventMessageWithoutGeofence(String vehicleName) {
    return 'Tu vehículo $vehicleName ha salido de una geocerca.';
  }

  @override
  String get next => 'Siguiente';

  @override
  String get skip => 'Omitir';

  @override
  String get getStarted => 'Comenzar';

  @override
  String get onboardingVehiclesTitle => 'Tus vehículos, siempre cerca';

  @override
  String get onboardingVehiclesBody =>
      'Mantén los vehículos importantes en un solo lugar.';

  @override
  String get onboardingMapTitle => 'Ve lo que importa en tiempo real';

  @override
  String get onboardingMapBody =>
      'Abre el mapa y conoce la última ubicación de cada vehículo.';

  @override
  String get onboardingAlertsTitle => 'Anticípate a lo importante';

  @override
  String get onboardingAlertsBody =>
      'Recibe avisos cuando un vehículo entra o sale de tus zonas importantes.';

  @override
  String get onboardingReadyTitle => 'Todo listo para moverte con confianza';

  @override
  String get onboardingReadyBody =>
      'Te ayudaremos a tener cada recorrido a la vista.';

  @override
  String get restartGuide => 'Ver guía de la app';

  @override
  String get restartGuideSubtitle =>
      'Vuelve a ver la bienvenida y los consejos';

  @override
  String get setupSecurityPin => 'Configura tu PIN de seguridad';

  @override
  String get changeSecurityPin => 'Cambiar PIN de seguridad';

  @override
  String get confirmIdentity => 'Confirma tu identidad';

  @override
  String get identityFailed =>
      'No se pudo verificar tu identidad. Inténtalo de nuevo.';

  @override
  String get pinRequestFailed =>
      'No se pudo completar la operación. Comprueba el estado del PIN.';

  @override
  String get pinTryLater => 'Demasiados intentos. Inténtalo más tarde.';

  @override
  String pinRetryAfter(int seconds) {
    return 'Demasiados intentos. Inténtalo de nuevo en $seconds s.';
  }

  @override
  String get securityPin => 'PIN de seguridad';

  @override
  String get securityPinDescription =>
      'Protege la desvinculacion de tus rastreadores con un PIN de 6 digitos.';

  @override
  String get securityPinSettingsDescription =>
      'Configura o cambia el PIN para desvincular rastreadores';

  @override
  String get securityPinLength => 'El PIN debe tener 6 digitos';

  @override
  String get confirmSecurityPin => 'Confirma tu PIN';

  @override
  String get securityPinDoesNotMatch => 'Los PIN no coinciden';

  @override
  String get enableBiometrics => 'Usar datos biometricos';

  @override
  String get enableBiometricsDescription =>
      'Usa Face ID, reconocimiento facial o huella para autorizar la desvinculacion.';

  @override
  String get securityPinRequired => 'Configura un PIN de seguridad';

  @override
  String get securityPinRequiredDescription =>
      'Debes configurar un PIN en Ajustes antes de desvincular un rastreador.';

  @override
  String get enterSecurityPinToUnlink =>
      'Ingresa tu PIN para desvincular el rastreador.';

  @override
  String get incorrectSecurityPin => 'El PIN es incorrecto';

  @override
  String get biometricsFailedUsePin =>
      'No se pudo verificar tu identidad. Ingresa tu PIN manualmente.';

  @override
  String get biometricsAuthenticationReason =>
      'Confirma tu identidad para desvincular el rastreador.';

  @override
  String get revokeSecurityPin => 'Revocar PIN de seguridad';

  @override
  String get revokeSecurityPinConfirmation =>
      'Al revocar el PIN, podras desvincular rastreadores sin autenticacion. Deseas continuar?';

  @override
  String get revoke => 'Revocar';

  @override
  String get enterCurrentSecurityPin =>
      'Ingresa tu PIN actual para administrar la seguridad.';

  @override
  String get unlinkTrackerBeforeDelete =>
      'No puedes eliminar este vehiculo mientras tenga un rastreador vinculado. Primero desvinculalo.';

  @override
  String get security => 'Seguridad';

  @override
  String get manageAlerts => 'Administrar alertas';

  @override
  String get manageAlertsDescription => 'Configura las alertas de geocercas';

  @override
  String get friends => 'Amigos';

  @override
  String get myFriends => 'Mis amigos';

  @override
  String get requests => 'Solicitudes';

  @override
  String get locationsTab => 'Ubicaciones';

  @override
  String get friendsStatus => 'Amigos';

  @override
  String get locationSharing => 'Compartir ubicacion';

  @override
  String get friendRequests => 'Solicitudes de amistad';

  @override
  String get friendSearchLabel => 'Nombre de usuario o correo exacto';

  @override
  String get search => 'Buscar';

  @override
  String get addFriend => 'Agregar amigo';

  @override
  String get incomingRequests => 'Solicitudes recibidas';

  @override
  String get outgoingRequests => 'Solicitudes enviadas';

  @override
  String get noIncomingRequests => 'No hay solicitudes recibidas.';

  @override
  String get noOutgoingRequests => 'No hay solicitudes enviadas.';

  @override
  String get noFriendRequests => 'No hay solicitudes de amistad.';

  @override
  String get noFriendsYet => 'Aun no tienes amigos.';

  @override
  String get friendRequestReceived => 'Quiere ser tu amigo';

  @override
  String get friendRequestPending => 'Solicitud pendiente';

  @override
  String get accept => 'Aceptar';

  @override
  String get reject => 'Rechazar';

  @override
  String get removeFriend => 'Eliminar amigo';

  @override
  String get block => 'Bloquear';

  @override
  String get blocked => 'Bloqueado';

  @override
  String get blockedUsers => 'Usuarios bloqueados';

  @override
  String get noBlockedUsers => 'No hay usuarios bloqueados.';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get receivedLocationShares => 'Ubicaciones compartidas recibidas';

  @override
  String get yourLocationShares => 'Tus ubicaciones compartidas';

  @override
  String get noReceivedShares => 'No hay ubicaciones compartidas recibidas.';

  @override
  String get noLocationShares =>
      'No hay ubicaciones compartidas activas o anteriores.';

  @override
  String get shareLocation => 'Compartir ubicacion';

  @override
  String get shareSelectFriendTitle => 'Selecciona un amigo';

  @override
  String get shareSelectVehiclesTitle =>
      'Selecciona los vehiculos para compartir';

  @override
  String get shareSelectDurationTitle => 'Selecciona la duracion';

  @override
  String get shareNoFriends =>
      'Agrega un amigo aceptado antes de compartir una ubicacion.';

  @override
  String get shareNoLinkedVehicles =>
      'No hay vehiculos con un rastreador vinculado para compartir.';

  @override
  String get socialAuthenticationRequired =>
      'Inicia sesion de nuevo para compartir una ubicacion.';

  @override
  String get shareDuration15Minutes => '15 minutos';

  @override
  String get shareDuration30Minutes => '30 minutos';

  @override
  String get shareDuration1Hour => '1 hora';

  @override
  String get shareDuration4Hours => '4 horas';

  @override
  String get shareDuration8Hours => '8 horas';

  @override
  String get shareDurationUntilRevoked => 'Hasta revocarla';

  @override
  String get shareStatusActive => 'Activo';

  @override
  String get shareStatusRevoked => 'Revocado';

  @override
  String get shareStatusExpired => 'Vencido';

  @override
  String get shareStatusUnknown => 'Desconocido';

  @override
  String shareSummary(int count, String duration, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vehiculos',
      one: 'vehiculo',
    );
    return '$count $_temp0 | $duration | $status';
  }

  @override
  String shareFrom(String name) {
    return 'Compartido por $name';
  }

  @override
  String shareTo(String name) {
    return 'Para $name';
  }

  @override
  String get locations => 'Ubicaciones';

  @override
  String sharedLocationDetails(String vehicleId, String time) {
    return 'Vehiculo $vehicleId | $time';
  }

  @override
  String get notAvailable => 'No disponible';

  @override
  String get noTimestamp => 'Sin fecha y hora';

  @override
  String get temporarySharedLocation => 'Ubicacion compartida temporalmente';

  @override
  String get home => 'Inicio';

  @override
  String get guestUser => 'usuario';

  @override
  String homeGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get homeTagline => 'Tu mundo, mas seguro';

  @override
  String get quickActions => 'Acciones rapidas';

  @override
  String get liveLocation => 'Ubicacion en vivo';

  @override
  String get zonesAndAlerts => 'Zonas y alertas';

  @override
  String get recentEvents => 'Eventos recientes';

  @override
  String get usageAndReports => 'Uso y reportes';

  @override
  String get realTime => 'En tiempo real';

  @override
  String get alerts => 'Alertas';

  @override
  String get trackerPlans => 'Planes DT Tracker';

  @override
  String get planSelectionIntro =>
      'Elige la proteccion que necesita cada vehiculo.';

  @override
  String get planEssentialDescription =>
      'Ubicacion en tiempo real, 7 dias de historial y 2 geocercas.';

  @override
  String get planProtectDescription =>
      'Todo Essential, 30 dias, compartir ubicacion e inmovilizacion remota.';

  @override
  String get planTotalDescription =>
      'Todo Protect, 12 meses, geocercas ilimitadas y proteccion avanzada.';

  @override
  String get planEssentialFeatureLocation => 'Ubicacion GPS en tiempo real';

  @override
  String get planEssentialFeatureStatus =>
      'Estado del vehiculo y del rastreador';

  @override
  String get planEssentialFeatureHistory => '7 dias de historial y 2 geocercas';

  @override
  String get planProtectFeatureIncluded => 'Todo lo incluido en Essential';

  @override
  String get planProtectFeatureHistory => '30 dias de historial y 10 geocercas';

  @override
  String get planProtectFeatureSharing =>
      'Compartir ubicacion e inmovilizacion remota';

  @override
  String get planTotalFeatureIncluded => 'Todo lo incluido en Protect';

  @override
  String get planTotalFeatureHistory =>
      '12 meses de historial y geocercas ilimitadas';

  @override
  String get planTotalFeatureProtection =>
      'Modo robo, seguimiento intensivo y usuarios autorizados';

  @override
  String get noData => 'Sin datos';

  @override
  String get invalidYear => 'Ingresa un ano valido';

  @override
  String get noGps => 'Sin GPS';

  @override
  String get gps => 'GPS';

  @override
  String get or => 'O';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get closePreview => 'Cerrar vista previa';

  @override
  String playbackProgress(int position, int total) {
    return '$position / $total';
  }

  @override
  String get addPhoto => 'Agregar foto';

  @override
  String get noPhotosYet => 'Aun no hay fotos';

  @override
  String deleteExclusiveZones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'También se eliminarán $count geocercas exclusivas de este vehículo.',
      one: 'También se eliminará 1 geocerca exclusiva de este vehículo.',
    );
    return '$_temp0';
  }

  @override
  String keepSharedZones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se conservarán $count geocercas compartidas.',
      one: 'Se conservará 1 geocerca compartida.',
    );
    return '$_temp0 Solo se retirará este vehículo.';
  }

  @override
  String deleteWithZones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminar vehículo y geocercas',
      one: 'Eliminar vehículo y geocerca',
    );
    return '$_temp0';
  }

  @override
  String get geofenceDeletionLimit =>
      'Hay más de 240 geocercas asociadas. Contacta con soporte para revisar las asociaciones.';

  @override
  String get accessoryTitle => 'Inmovilización';

  @override
  String get accessoryVerified => 'Instalado y verificado';

  @override
  String get accessoryPending => 'Instalación pendiente';

  @override
  String get accessoryReview => 'Se requiere una nueva verificación';

  @override
  String get accessoryRemoved => 'Relevador retirado';

  @override
  String get accessoryInactive => 'Sin suscripción vigente.';

  @override
  String get accessoryUpgrade => 'Se requiere Protect o Total.';

  @override
  String get accessoryInstall =>
      'Contacta a soporte para verificar la instalación.';

  @override
  String get accessoryQualified => 'Plan e instalación verificados.';

  @override
  String get accessoryDisabled => 'La inmovilización está deshabilitada.';

  @override
  String get accessoryRetry => 'Actualizar complemento';

  @override
  String get accessoryError => 'No se pudo verificar el complemento.';
}

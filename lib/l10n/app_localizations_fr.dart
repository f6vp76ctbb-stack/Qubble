// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class L10nFr extends L10n {
  L10nFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Qubble';

  @override
  String get commonPlay => 'Jouer';

  @override
  String get commonLater => 'Plus tard';

  @override
  String get commonNotNow => 'Pas maintenant';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonBuy => 'Acheter';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCollect => 'Récupérer';

  @override
  String get nameNewName => 'Nouveau nom';

  @override
  String get nameFieldLabel => 'Nom';

  @override
  String get piggyFullTitle => 'La tirelire est pleine !';

  @override
  String get piggyKeepSaving => 'Continuer d’économiser';

  @override
  String piggyProgress(int coins, int capacity) {
    return '$coins sur $capacity récoltées.';
  }

  @override
  String get homeContinueRun => 'Continuer';

  @override
  String get homeVideo => 'Vidéo';

  @override
  String get commonGotIt => 'Compris';

  @override
  String get commonHome => 'Accueil';

  @override
  String get commonScore => 'SCORE';

  @override
  String get commonBest => 'RECORD';

  @override
  String commonLevelShort(int level) {
    return 'Niveau $level';
  }

  @override
  String get homeNewRun => 'Commencer une nouvelle partie';

  @override
  String get homeBackToExit => 'Appuie encore sur retour pour quitter';

  @override
  String get homeEnableLeaderboard => 'Rejoindre le classement';

  @override
  String get homeBestScore => 'MEILLEUR SCORE';

  @override
  String get homeDailyChallenge => 'Défi du jour';

  @override
  String get homeDailyOpenToday => 'À jouer aujourd’hui';

  @override
  String homeDailyNextIn(String time) {
    return 'Prochain défi dans $time';
  }

  @override
  String homeDailyStreakDays(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'Série de $streak jours',
      one: 'Série de $streak jour',
    );
    return '$_temp0';
  }

  @override
  String get homeLeaderboard => 'Classement';

  @override
  String get homePuzzleMode => 'Mode puzzle';

  @override
  String get homeHowToPlay => 'Comment jouer à Qubble';

  @override
  String get homeWeekendBonus => 'Week-end : pièces doublées !';

  @override
  String homeNextUnlock(int level, String name) {
    return 'Niveau $level : $name';
  }

  @override
  String homeXpProgress(int xp, int goal) {
    return '$xp / $goal XP';
  }

  @override
  String get nameChangeTitle => 'Changer de nom';

  @override
  String get nameChangeExplainer =>
      'Ton nom est ton identité dans le classement, il est donc fixe. Tu peux acheter un changement de nom unique.';

  @override
  String get nameChangeAfterPurchase =>
      'Après l’achat, touche à nouveau ton nom pour le modifier.';

  @override
  String get nameJoinedLeaderboard => 'Tu es maintenant dans le classement.';

  @override
  String nameProblemTooShort(int min) {
    return 'Au moins $min caractères.';
  }

  @override
  String nameProblemTooLong(int max) {
    return 'Au plus $max caractères.';
  }

  @override
  String get nameProblemInvalidCharacters =>
      'Uniquement des lettres latines (A–Z, accents compris), des chiffres, des espaces, _ et -.';

  @override
  String get nameProblemOffensive => 'Choisis un autre nom, s’il te plaît.';

  @override
  String get piggyTitle => 'Tirelire';

  @override
  String get piggyFillingHint =>
      'Ta tirelire se remplit quand tu effaces des lignes.';

  @override
  String get piggyOpenNow => 'Ouvrir maintenant';

  @override
  String get piggyVideoHint =>
      'Open it with a bonus video whenever you like and collect what\'s inside.';

  @override
  String piggyFullVideo(int coins) {
    return 'Watch a bonus video and collect $coins coins.';
  }

  @override
  String get gameNewPiecesVideo => 'Nouvelles pièces (vidéo)';

  @override
  String get gameTapBoardCell => 'Touche une case du plateau';

  @override
  String get gameDailyChallengeLabel => 'DÉFI DU JOUR';

  @override
  String get gameOver => 'Partie terminée';

  @override
  String gameBombNeedsCoins(String missing) {
    return 'Il te manque $missing pièces pour la bombe.';
  }

  @override
  String get gameBombNotHere => 'La bombe ne marche pas ici pour le moment.';

  @override
  String gameNeedsCoins(String missing) {
    return 'Il te manque $missing pièces pour ça.';
  }

  @override
  String get gameNotRightNow => 'Impossible pour le moment.';

  @override
  String get gameRunSaved => 'Partie enregistrée : « Continuer » dans le menu.';

  @override
  String get gameOverNoFit =>
      'Plus aucune de tes pièces ne rentre sur le plateau.';

  @override
  String get gameOverNoFitNoRotations =>
      'Plus aucune de tes pièces ne rentre, et tu n’as plus de rotations.';

  @override
  String get gameStarterOfferUnavailable => 'Indisponible pour le moment';

  @override
  String gameStarterOfferPrice(String price) {
    return '$price — je le prends';
  }

  @override
  String gameComboMultiplier(int combo) {
    return 'COMBO x$combo';
  }

  @override
  String gameAchievementUnlocked(String title) {
    return 'Succès : $title';
  }

  @override
  String get gameBestSubmitted => 'Nouveau record envoyé';

  @override
  String get gameReviveFor => 'Continuer · ';

  @override
  String gameRewardUnlocked(String name) {
    return 'Débloqué : $name';
  }

  @override
  String get gameStarterOfferTitle => 'Pack de départ';

  @override
  String gameOverPoints(int score) {
    return '$score points';
  }

  @override
  String get gameNewRecord => 'Nouveau record !';

  @override
  String gameStreakDays(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'Série de $streak jours',
      one: 'Série de $streak jour',
    );
    return '$_temp0';
  }

  @override
  String get gameDoubleCoins => 'Doubler les pièces';

  @override
  String get gameDoubleDaily => 'Doubler la récompense';

  @override
  String get gamePlayAgain => 'Rejouer';

  @override
  String gameLevelReached(int level) {
    return 'Niveau $level atteint !';
  }

  @override
  String gameLevelsGained(int count, int level) {
    return '$count niveaux gagnés : niveau $level !';
  }

  @override
  String get gameStarterOfferReward => '1200 pièces + thème Bois';

  @override
  String gameStarterOfferTimeLeft(int hours) {
    return 'Plus que $hours h, offre unique !';
  }

  @override
  String get boosterUndo => 'Annuler';

  @override
  String get boosterSwap => 'Échanger';

  @override
  String get boosterBomb => 'Bombe';

  @override
  String get boosterNoRotationsLeft =>
      'Plus de rotations : efface des lignes pour recharger !';

  @override
  String get onboardingDragPiece => 'Fais glisser un bloc sur la grille';

  @override
  String get onboardingFillLine => 'Remplis une ligne ou une colonne entière';

  @override
  String get onboardingLinesClear =>
      'Les lignes pleines disparaissent : des points !';

  @override
  String get coachHintCombo =>
      'Combo ! Efface encore en 3 coups pour le garder';

  @override
  String get coachHintFever => 'FIÈVRE ! Points doublés tant que ça brille';

  @override
  String get coachHintTurnHow =>
      'Touche une pièce pour la tourner, ou tiens-la et touche avec un deuxième doigt';

  @override
  String get coachHintRotation =>
      'Chaque pièce tournée utilise une rotation ; ensuite elle tourne librement';

  @override
  String get coachHintBooster => 'Astuce : tu peux utiliser des bonus en bas';

  @override
  String get coachHintStrategy =>
      'Astuce : pas toutes les lignes d’un coup, garde de la place pour les grandes pièces';

  @override
  String get dailyStreakLabel => 'Série';

  @override
  String get dailyBestLabel => 'Record du jour';

  @override
  String dailyHistoryNote(int days) {
    return 'Les $days derniers jours sont conservés.';
  }

  @override
  String dailyDayPlayed(int day) {
    return 'Le $day : joué';
  }

  @override
  String dailyDayMissed(int day) {
    return 'Le $day : pas joué';
  }

  @override
  String get homeDailyCalendar => 'Calendrier';

  @override
  String get dailyShareButton => 'Partager le résultat';

  @override
  String dailyShareHeadline(String date) {
    return 'Qubble · Défi du jour $date';
  }

  @override
  String dailyShareStats(String score, int combo) {
    return '$score points · meilleur combo x$combo';
  }

  @override
  String dailySharePlay(String url) {
    return 'Jouer : $url';
  }

  @override
  String gameComboMovesLeft(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: 'Combo : encore $moves coups',
      one: 'Combo : encore $moves coup',
    );
    return '$_temp0';
  }

  @override
  String get dailyShareCopied => 'Résultat copié dans le presse-papiers';

  @override
  String get adNotAvailable =>
      'Aucune vidéo disponible pour le moment. Réessaie dans un instant';

  @override
  String get howToPlaySpeedTitle => 'Bonus de vitesse';

  @override
  String get howToPlaySpeedBody =>
      'Placer vite ajoute jusqu’à 30 % à chaque ligne effacée. Le bonus diminue entre 1,5 et 4 secondes et il est plafonné : la vitesse paie sans décider de la partie, et une partie lente et réfléchie peut encore battre une partie rapide et précipitée.';

  @override
  String gameSpeedBonus(int percent) {
    return '+$percent %';
  }

  @override
  String gameSpeedBonusSemantics(int percent) {
    return 'Bonus de vitesse de $percent pour cent';
  }

  @override
  String get iapDiamondsSmall => '100 diamants';

  @override
  String get iapDiamondsMedium => '350 diamants';

  @override
  String get iapDiamondsLarge => '1 000 diamants';

  @override
  String get howToPlayTitle => 'Comment jouer à Qubble';

  @override
  String get howToPlayIntroHeadline =>
      'Facile à prendre en main.\nRécompense l’anticipation.';

  @override
  String get howToPlayIntroBody =>
      'Garde le plateau dégagé et bats ton record.';

  @override
  String get howToPlayIntroSemantics =>
      'But du jeu. Garde le plateau dégagé et bats ton record.';

  @override
  String get howToPlayDragTitle => 'Glisse et pose';

  @override
  String get howToPlayDragBody =>
      'Fais glisser l’une des trois pièces sur des cases libres. Quand les trois sont posées, tu en reçois trois nouvelles automatiquement.';

  @override
  String get howToPlayClearTitle => 'Efface des lignes';

  @override
  String get howToPlayClearBody =>
      'Remplis une ligne ou une colonne entière. Les lignes pleines disparaissent et libèrent de la place pour ton prochain coup.';

  @override
  String get howToPlayTurnTitle => 'Tourner les pièces';

  @override
  String get howToPlayTurnBody =>
      'Touche une pièce de la réserve pour la tourner. Pendant que tu tiens une pièce, touche l’écran avec un deuxième doigt pour la tourner en main. Tourner une pièce utilise une rotation ; ensuite elle tourne autant que tu veux jusqu’à ce que tu la poses. Chaque coup qui efface des lignes rend une rotation, jusqu’à trois. Dans tes deux premiers niveaux, tourner est gratuit, sauf dans le Défi du jour.';

  @override
  String get howToPlayComboTitle => 'Enchaîne les combos';

  @override
  String get howToPlayComboBody =>
      'Efface une autre ligne en trois coups maximum. Chaque combo supplémentaire augmente ton multiplicateur de points. Le combo compte les coups, pas les secondes : il ne s’arrête jamais pendant que tu réfléchis.';

  @override
  String get howToPlayFeverTitle => 'Déclenche la fièvre';

  @override
  String get howToPlayFeverBody =>
      'Effacer des lignes remplit la jauge de fièvre. Quand elle est pleine, la prochaine explosion compte double : prépare tes gros coups.';

  @override
  String get howToPlayBoosterTitle => 'Utilise bien les bonus';

  @override
  String get howToPlayBoosterBody =>
      'Les bonus sauvent les parties serrées. Tu peux aussi toucher une pièce de la réserve pour la faire tourner.';

  @override
  String get howToPlayDailyTitle => 'Défi du jour et série';

  @override
  String get howToPlayDailyBody =>
      'Le défi du jour utilise les mêmes pièces pour tout le monde. Joue chaque jour pour allonger ta série et ton bonus.';

  @override
  String get howToPlayPiggyTitle => 'Remplis la tirelire';

  @override
  String get howToPlayPiggyVideoBody =>
      'Every cleared line fills your piggy bank. Open it with a bonus video to collect the coins.';

  @override
  String get leaderboardTitle => 'Classement';

  @override
  String get leaderboardUnreachable =>
      'Classement indisponible.\nRéessaie avec une connexion Internet.';

  @override
  String get leaderboardEmpty =>
      'Aucune entrée pour l’instant.\nSois le premier !';

  @override
  String leaderboardSubmitting(int score) {
    return 'Ton record ($score) est en cours d’envoi…';
  }

  @override
  String get leaderboardAutoSubmit => 'Ton record est envoyé automatiquement.';

  @override
  String get puzzleModeTitle => 'Mode puzzle';

  @override
  String puzzleLevelTitle(int level) {
    return 'Puzzle $level';
  }

  @override
  String puzzleMoveCounter(int moves, int target) {
    return 'Coups : $moves   •   Objectif : $target pour 3 étoiles';
  }

  @override
  String get puzzleSolved => 'Résolu !';

  @override
  String get puzzleLeaveTitle => 'Quitter le puzzle ?';

  @override
  String get puzzleLeaveBody => 'Ta progression dans ce puzzle sera perdue.';

  @override
  String get puzzleKeepPlaying => 'Continuer';

  @override
  String get puzzleLeave => 'Quitter';

  @override
  String get puzzleStuckTitle => 'Bloqué';

  @override
  String get puzzleRestart => 'Recommencer';

  @override
  String get commonActive => 'Actif';

  @override
  String get commonRestore => 'Restaurer';

  @override
  String get skinsExchangeGold => 'Échanger de l’or';

  @override
  String statsAchievementsRatio(int unlocked, int total) {
    return '$unlocked / $total';
  }

  @override
  String get trayRotatePiece => 'Tourner la pièce';

  @override
  String get puzzleNextLevel => 'Niveau suivant';

  @override
  String get puzzleBackToOverview => 'Retour à la liste';

  @override
  String get puzzleUnsolvable =>
      'Le plateau ne peut plus être vidé à partir d’ici.';

  @override
  String get puzzleExtraMoveVideo => 'Coup bonus (vidéo)';

  @override
  String get puzzleHintVideo => 'Indice (vidéo)';

  @override
  String get puzzleNoHint =>
      'Aucun indice possible à partir d\'ici. Recommence ce puzzle.';

  @override
  String puzzleSolvedCount(int solved) {
    String _temp0 = intl.Intl.pluralLogic(
      solved,
      locale: localeName,
      other: '$solved résolus',
      one: '$solved résolu',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get storageFailureTitle => 'Qubble ne peut pas charger ta sauvegarde';

  @override
  String get storageFailureBody =>
      'Redémarre l’application. Si l’erreur persiste, seule une réinstallation peut aider. Tu peux la signaler via Paramètres › Avis.';

  @override
  String get iapUnavailable =>
      'Cette offre n’est pas disponible pour le moment.';

  @override
  String get iapFailed => 'L’achat n’a pas abouti. Rien n’a été débité.';

  @override
  String get settingsResetProgress => 'Réinitialiser la progression';

  @override
  String get settingsResetProgressSubtitle =>
      'Score, pièces, niveau et progression reviennent au début. Les achats, le nom et les cosmétiques sont conservés.';

  @override
  String get settingsResetConfirmTitle => 'Réinitialiser la progression ?';

  @override
  String get settingsResetConfirmBody =>
      'Le meilleur score, les pièces, le niveau, la série et toute la progression seront supprimés. Impossible de revenir en arrière.\n\nTes achats, ton nom et les thèmes et skins débloqués sont conservés.';

  @override
  String get settingsResetConfirmAction => 'Réinitialiser';

  @override
  String get settingsResetDone => 'Progression réinitialisée.';

  @override
  String get settingsSectionGame => 'Jeu';

  @override
  String get settingsSectionSoundHaptics => 'Son et vibrations';

  @override
  String get settingsSectionReminders => 'Rappels';

  @override
  String get settingsSectionPurchases => 'Achats';

  @override
  String get settingsSectionHelpOut => 'Donner un coup de main';

  @override
  String get settingsSectionLegal => 'Mentions légales';

  @override
  String get settingsSectionLanguage => 'Langue';

  @override
  String get settingsGuide => 'Comment jouer';

  @override
  String get settingsGuideSubtitle => 'Règles, combos, fièvre et bonus';

  @override
  String get settingsSound => 'Son';

  @override
  String get settingsMusic => 'Musique';

  @override
  String get settingsHaptics => 'Vibrations';

  @override
  String get settingsHapticsOff => 'Désactivées';

  @override
  String get settingsHapticsLight => 'Légères';

  @override
  String get settingsHapticsStrong => 'Fortes';

  @override
  String get settingsSectionAccessibility => 'Confort';

  @override
  String get settingsReducedEffects => 'Effets réduits';

  @override
  String get settingsReducedEffectsHint =>
      'Moins de particules, pas de secousses ni de lueur';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSubtitle =>
      'Rappel quotidien et protection de série';

  @override
  String get settingsNotificationsSystemHint =>
      'Autorise-les dans les paramètres du système.';

  @override
  String get settingsLanguageSystem => 'Langue du système';

  @override
  String get settingsSupporterThanks => 'Soutien : merci !';

  @override
  String get settingsSupporterPack => 'Pack soutien';

  @override
  String get settingsSupporterPackSubtitle =>
      'Thème et skin exclusifs + 1 500 pièces';

  @override
  String get settingsRestorePurchases => 'Restaurer les achats';

  @override
  String get settingsRestoring => 'Restauration des achats…';

  @override
  String get settingsRateApp => 'Noter l’application';

  @override
  String get settingsRateAppSubtitle => 'Laisse une note sur le store';

  @override
  String get settingsStoreUnavailable =>
      'Le store n’est pas disponible sur cet appareil.';

  @override
  String get settingsFeedback => 'Donner ton avis';

  @override
  String get settingsFeedbackSubtitle => 'Signale idées et bugs (via GitHub)';

  @override
  String get settingsAdPrivacy => 'Confidentialité des pubs';

  @override
  String get settingsAdPrivacySubtitle =>
      'Voir ou modifier ton consentement publicitaire';

  @override
  String get settingsAdPrivacyUnavailable =>
      'Aucune option publicitaire n’est requise sur cet appareil.';

  @override
  String get settingsPrivacy => 'Politique de confidentialité';

  @override
  String get settingsImprint => 'Mentions légales';

  @override
  String get settingsPageOpenFailed => 'La page n’a pas pu être ouverte.';

  @override
  String get settingsFooter => 'Qubble • Puzzle de blocs hors ligne';

  @override
  String get settingsAdminSection => 'Admin (test)';

  @override
  String get settingsAdminEnabled => 'Mode admin activé';

  @override
  String settingsAdminTapsLeft(int count) {
    return 'Encore $count touches pour le mode admin';
  }

  @override
  String settingsAdminCoins(int coins) {
    return '$coins pièces';
  }

  @override
  String get settingsAdminCoinsSubtitle =>
      'Pour les tests uniquement, jamais dans les captures de la version finale';

  @override
  String settingsAdminAddCoins(int amount) {
    return '+$amount pièces';
  }

  @override
  String get settingsAdminResetCoins => 'Remettre les pièces à 0';

  @override
  String get feedbackTitle => 'Avis';

  @override
  String get feedbackIntroShort =>
      'Qu’est-ce qui te plaît, t’agace ou te manque ? Les petits détails aident aussi : plus c’est concret, mieux c’est.';

  @override
  String feedbackAttachmentNote(String build) {
    return 'Seuls $build et ton type d’appareil sont joints, pour que je sache de quelle version tu parles.';
  }

  @override
  String get feedbackSendByMail => 'Envoyer par e-mail';

  @override
  String get feedbackPreferGithub => 'Plutôt une issue GitHub';

  @override
  String get feedbackThanksMail =>
      'Merci ! Il ne reste qu’à envoyer le message.';

  @override
  String get feedbackNoMailApp =>
      'Aucune application e-mail trouvée. Essaie l’option GitHub ci-dessous.';

  @override
  String get feedbackEmptyHint => 'Écris d’abord quelque chose.';

  @override
  String get leaderboardRefresh => 'Actualiser';

  @override
  String get leaderboardRetry => 'Réessayer';

  @override
  String get feedbackHint => 'Ton avis…';

  @override
  String get feedbackSubmit => 'Envoyer l’avis';

  @override
  String get feedbackOpenFailed =>
      'Impossible d’ouvrir GitHub. Réessaie plus tard.';

  @override
  String get feedbackGithubNote =>
      'GitHub s’ouvre : touche « Submit new issue » là-bas. (Une connexion GitHub unique est nécessaire.) L’issue est publique.';

  @override
  String get shopTitle => 'Boutique';

  @override
  String get shopWebDemoNote =>
      'Les achats ne sont disponibles que dans l’application du Play Store. Cette version web est une démo gratuite : tu peux quand même tout y jouer.';

  @override
  String get shopSupporterExplainer =>
      'Qubble n’impose aucune publicité : tu n’as jamais rien à acheter. Le pack soutien (thème Aurora, skin Cristal, 1 500 pièces, badge de soutien) est un merci pour ton soutien au jeu. Seuls le pack soutien et le thème Néon peuvent être restaurés depuis ton compte du store ; tout le reste de ce que tu achètes est enregistré avec ta progression sur cet appareil.';

  @override
  String get shopSupporterContents =>
      'Thème Aurora + skin Cristal + 1 500 pièces';

  @override
  String get themesTitle => 'Thèmes';

  @override
  String get themesSupporterOnly =>
      'Exclusif au pack soutien (voir la boutique)';

  @override
  String get skinsTitle => 'Skins de blocs';

  @override
  String get skinsNotEnoughCoins => 'Pas assez de pièces';

  @override
  String get skinsNotEnoughGold => 'Pas assez d’or.';

  @override
  String skinsExchangeHint(int gold) {
    return '$gold or = 1 diamant. Les diamants débloquent les plus beaux skins : prends ton temps pour les réunir.';
  }

  @override
  String get statsTitle => 'Statistiques';

  @override
  String get statsAverageScore => 'Score moyen';

  @override
  String get statsBestCombo => 'Meilleur combo';

  @override
  String get statsGames => 'Parties';

  @override
  String get statsLinesCleared => 'Lignes effacées';

  @override
  String get statsPiecesPlaced => 'Pièces posées';

  @override
  String get statsCoins => 'Pièces';

  @override
  String questCombo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Atteins un combo x$countString';
  }

  @override
  String questScore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Dépasse $countString points en une partie';
  }

  @override
  String get achievementsTitle => 'Succès';

  @override
  String get achievementFirstGameTitle => 'Première partie';

  @override
  String get achievementFirstGameBody => 'Joue ta première partie';

  @override
  String get achievementGames25Title => 'Habitué';

  @override
  String get achievementGames25Body => 'Joue 25 parties';

  @override
  String get achievementGames100Title => 'Accro';

  @override
  String get achievementGames100Body => 'Joue 100 parties';

  @override
  String get achievementScore1kTitle => 'Grimpeur';

  @override
  String get achievementScore1kBody => 'Atteins 1 000 points';

  @override
  String get achievementScore5kTitle => 'Pro';

  @override
  String get achievementScore5kBody => 'Atteins 5 000 points';

  @override
  String get achievementScore10kTitle => 'Maître';

  @override
  String get achievementScore10kBody => 'Atteins 10 000 points';

  @override
  String get achievementScore25kTitle => 'Légende';

  @override
  String get achievementScore25kBody => 'Atteins 25 000 points';

  @override
  String get achievementLines100Title => 'Soigneux';

  @override
  String get achievementLines100Body => 'Efface 100 lignes au total';

  @override
  String get achievementLines1000Title => 'Grand ménage';

  @override
  String get achievementLines1000Body => 'Efface 1 000 lignes au total';

  @override
  String get achievementCombo5Title => 'Apprenti combo';

  @override
  String get achievementCombo5Body => 'Atteins un combo x5';

  @override
  String get achievementCombo10Title => 'Roi du combo';

  @override
  String get achievementCombo10Body => 'Atteins un combo x10';

  @override
  String get achievementLevel10Title => 'Expérimenté';

  @override
  String get achievementLevel10Body => 'Atteins le niveau 10';

  @override
  String get achievementLevel20Title => 'Vétéran';

  @override
  String get achievementLevel20Body => 'Atteins le niveau 20';

  @override
  String get achievementStreak7Title => 'Semaine parfaite';

  @override
  String get achievementStreak7Body => 'Une série quotidienne de 7 jours';

  @override
  String get achievementStreak30Title => 'Mois parfait';

  @override
  String get achievementStreak30Body => 'Une série quotidienne de 30 jours';

  @override
  String get achievementPuzzles10Title => 'Cerveau';

  @override
  String get achievementPuzzles10Body => 'Résous 10 puzzles';

  @override
  String get achievementPieces5000Title => 'Bâtisseur';

  @override
  String get achievementPieces5000Body => 'Pose 5 000 pièces';

  @override
  String streakRepairTitle(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'Ta série de $streak jours est en danger !',
      one: 'Ta série de $streak jour est en danger !',
    );
    return '$_temp0';
  }

  @override
  String get streakRepairBody => 'Tu n’as pas joué hier. Sauve ta série :';

  @override
  String get streakRepairFailed => 'Réparation impossible.';

  @override
  String comebackGift(int coins) {
    return 'Content de te revoir ! +$coins pièces';
  }

  @override
  String get notificationsOptInTitle => 'Des rappels ?';

  @override
  String get notificationsOptInBody =>
      'On te rappelle ton défi du jour et on protège ta série ? Tu peux changer ça à tout moment dans les paramètres.';

  @override
  String get notificationsOptInAccept => 'Oui, volontiers';

  @override
  String get notificationChannelDescription =>
      'Rappel quotidien, alerte de série, retour';

  @override
  String get notificationDailyTitle => 'Ton défi du jour t’attend 🧩';

  @override
  String get notificationDailyBody => 'Joue le défi d’aujourd’hui !';

  @override
  String notificationStreakTitle(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '🔥 Ta série de $streak jours est en danger !',
      one: '🔥 Ta série de $streak jour est en danger !',
    );
    return '$_temp0';
  }

  @override
  String get notificationStreakBody => 'Joue aujourd’hui pour la garder.';

  @override
  String get notificationComebackTitle => 'Tes blocs t’attendent 🧩';

  @override
  String get notificationComebackBody => 'Reviens récupérer un cadeau !';

  @override
  String get iapSupporterPack => 'Pack soutien';

  @override
  String get iapCoinsSmall => '500 pièces';

  @override
  String get iapCoinsMedium => '2 000 pièces';

  @override
  String get iapCoinsLarge => '6 000 pièces';

  @override
  String get iapStarterPack => 'Pack de départ';

  @override
  String get iapRename => 'Changement de nom';

  @override
  String get iapNeonTheme => 'Thème Néon';

  @override
  String get settingsLeaderboardDelete => 'Supprimer mon entrée du classement';

  @override
  String get settingsLeaderboardDeleteSubtitle =>
      'Retire ton nom et ton score de la liste publique';

  @override
  String get settingsLeaderboardDeleteConfirmTitle => 'Supprimer ton entrée ?';

  @override
  String get settingsLeaderboardDeleteConfirmBody =>
      'Ton nom et ton score seront retirés du classement. Ta progression dans le jeu ne change pas. Tu peux rejoindre le classement à nouveau quand tu veux.';

  @override
  String get settingsLeaderboardDeleteDone =>
      'Ton entrée du classement a été supprimée.';

  @override
  String get settingsLeaderboardDeleteFailed =>
      'L’entrée n’a pas pu être supprimée. Vérifie ta connexion et réessaie.';

  @override
  String get leaderboardReport => 'Signaler ce nom';

  @override
  String get leaderboardBlock => 'Bloquer';

  @override
  String leaderboardBlocked(String name) {
    return '$name est masqué pour toi';
  }

  @override
  String get leaderboardUndo => 'Annuler';

  @override
  String leaderboardBlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées masquées par toi',
      one: '$count entrée masquée par toi',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardUnblockAll => 'Réafficher';

  @override
  String get leaderboardReportUnavailable =>
      'Le signalement est indisponible pour le moment.';

  @override
  String get leaderboardReportSent => 'Merci, ton signalement est en route.';

  @override
  String get leaderboardRules =>
      'Les noms sont publics. Pas d’insultes, pas de propos haineux, et rien qui identifie une personne réelle. Les noms qui enfreignent cette règle sont supprimés.';

  @override
  String get leaderboardRulesAccept => 'J’ai compris';

  @override
  String achievementsUnlockedCount(int unlocked, int total) {
    return '$unlocked sur $total débloqués';
  }

  @override
  String get settingsSectionData => 'Données enregistrées';

  @override
  String get themeClassic => 'Classique';

  @override
  String get themeFade => 'Pastel';

  @override
  String get themeNeon => 'Néon';

  @override
  String get themeOcean => 'Océan';

  @override
  String get themeWood => 'Bois';

  @override
  String get themeSunset => 'Coucher de soleil';

  @override
  String get themeForest => 'Forêt';

  @override
  String get themeAurora => 'Aurora';

  @override
  String get skinClassic => 'Classique';

  @override
  String get skinGradient => 'Dégradé';

  @override
  String get skinOutline => 'Contour';

  @override
  String get skinGlossy => 'Brillant';

  @override
  String get skinStripe => 'Rayures';

  @override
  String get skinBevel => 'Relief';

  @override
  String get skinGlow => 'Lueur';

  @override
  String get skinCrystal => 'Cristal';

  @override
  String rewardThemeName(String name) {
    return 'Thème $name';
  }

  @override
  String rewardSkinName(String name) {
    return 'Skin $name';
  }

  @override
  String get skinPulse => 'Pulsation';

  @override
  String get skinShimmer => 'Chatoiement';

  @override
  String get skinWave => 'Vague';

  @override
  String get skinEmber => 'Braise';

  @override
  String get skinPrism => 'Prisme';

  @override
  String get skinStardust => 'Poussière d’étoiles';

  @override
  String get skinCircuit => 'Circuit';

  @override
  String get skinRipple => 'Ondes';

  @override
  String achievementRewardSkin(String name) {
    return 'Skin animé : $name';
  }

  @override
  String skinsAchievementReward(String achievement) {
    return 'Récompense de succès : $achievement';
  }

  @override
  String get namePromptBody =>
      'Choisis un nom et ton meilleur score apparaîtra dans le classement. Sans nom, tu continues à jouer anonymement.';

  @override
  String get nameTaken => 'Ce nom est déjà pris. Essaie-en un autre.';

  @override
  String get nameCheckFailed =>
      'Impossible de vérifier le nom. Es-tu connecté ? Réessaie dans un instant.';

  @override
  String nameLost(String name) {
    return '$name appartient maintenant à un autre joueur. Choisis un nouveau nom, gratuitement.';
  }

  @override
  String get themeCandy => 'Bonbon';

  @override
  String get themeVolcano => 'Volcan';

  @override
  String get themeGlacier => 'Glacier';

  @override
  String get skinPixel => 'Pixel';

  @override
  String get skinMarble => 'Marbre';

  @override
  String get skinJelly => 'Gelée';

  @override
  String get skinLiquid => 'Liquide';

  @override
  String get skinFizz => 'Bulles';

  @override
  String get skinPlasma => 'Plasma';

  @override
  String get designsTitle => 'Designs';

  @override
  String get designsNotEnoughDiamonds => 'Pas assez de diamants.';

  @override
  String get designsOwned => 'Acquis';

  @override
  String get designsAchievementOnly => 'Succès';

  @override
  String get designsSupporterOnly => 'Soutien';

  @override
  String get designsPreview => 'Aperçu';

  @override
  String get designsGetDiamonds => 'Obtenir des diamants';

  @override
  String get shopDealTitle => 'Offre du jour';

  @override
  String get shopAnimatedSkins => 'Skins animés';

  @override
  String get shopNewDesigns => 'Nouveaux designs';

  @override
  String get shopDiamonds => 'Diamants';

  @override
  String get shopPacks => 'Packs';

  @override
  String get shopBestValue => 'Meilleure affaire';

  @override
  String get shopDiamondsBlurb =>
      'Pour les skins animés et les nouveaux designs.';

  @override
  String get shopCoinsBlurb => 'Pour les thèmes, les skins et les bonus.';

  @override
  String get shopNeonBlurb => 'Débloque le Thème Néon tout de suite.';

  @override
  String get shopRenameBlurb => 'Change ton nom dans le classement.';

  @override
  String shopHoursLeft(int hours) {
    return 'Encore $hours h';
  }

  @override
  String shopNewDealIn(String time) {
    return 'Nouvelle offre dans $time';
  }

  @override
  String shopDesignUnlocked(String name) {
    return '$name débloqué !';
  }

  @override
  String get questsTitle => 'Quêtes';

  @override
  String get questsDaily => 'Quotidiennes';

  @override
  String get questsWeekly => 'Hebdomadaires';

  @override
  String get questsMonthly => 'Mensuelles';

  @override
  String questsNewIn(String time) {
    return 'Nouvelles quêtes dans $time';
  }

  @override
  String get questsBonus => 'Bonus pour toutes';

  @override
  String get questsBonusEarned => 'Bonus obtenu';

  @override
  String get questRounds => 'Joue des parties';

  @override
  String get questLines => 'Efface des lignes';

  @override
  String get questPieces => 'Pose des pièces';

  @override
  String get questDailyChallenge => 'Joue le défi du jour';

  @override
  String get questPuzzles => 'Résous de nouveaux puzzles';

  @override
  String get questDays => 'Joue plusieurs jours différents';

  @override
  String get questDailySets => 'Termine toutes les quêtes du jour';

  @override
  String get questsSetDaily => 'Toutes les quêtes du jour faites !';

  @override
  String get questsSetWeekly => 'Toutes les quêtes de la semaine faites !';

  @override
  String get questsSetMonthly => 'Toutes les quêtes du mois faites !';

  @override
  String get leaderboardTabScore => 'Meilleur score';

  @override
  String get leaderboardTabPuzzle => 'Étoiles des puzzles';

  @override
  String get leaderboardPuzzleAutoSubmit =>
      'Tes étoiles des puzzles sont envoyées automatiquement.';

  @override
  String leaderboardPuzzleSubmitting(int stars) {
    return 'Envoi de tes étoiles des puzzles ($stars) …';
  }

  @override
  String get dailyGoalTitle => 'Objectif du jour';

  @override
  String dailyGoalPoints(String points) {
    return '$points points';
  }

  @override
  String get dailyChestOpened => 'Coffre de série ouvert !';

  @override
  String dailyNextChest(int day) {
    return 'Prochain coffre : jour $day de série';
  }

  @override
  String get dailyExplainer =>
      'Aujourd\'hui, tout le monde joue la même grille, et ta première partie compte. Atteins les paliers d\'étoiles pour des pièces en plus, garde ta série pour des coffres de diamants et découvre ton classement du jour.';

  @override
  String dailyRank(int rank, int total) {
    return 'Rang $rank sur $total aujourd\'hui';
  }

  @override
  String get dailyRankNeedsName =>
      'Choisis un nom pour apparaître dans le classement.';

  @override
  String get dailyRankingButton => 'Classement du jour';

  @override
  String get leaderboardTabDaily => 'Défi du jour';

  @override
  String get leaderboardDailyFooter =>
      'La même grille pour tous, la première partie compte. Un nouveau classement chaque jour.';

  @override
  String notificationChestBody(int diamonds) {
    return 'Joue le défi du jour pour ouvrir ton coffre de série : $diamonds 💎';
  }

  @override
  String get themePumpkin => 'Citrouille';

  @override
  String get themeXmas => 'Christmas Night';

  @override
  String get winterTitle => 'Winter with the Qubbies';

  @override
  String winterBannerNext(int door) {
    return 'Finish a run today to open door $door of 12.';
  }

  @override
  String get winterBannerTomorrow =>
      'Today\'s door is open. The next one opens tomorrow.';

  @override
  String get winterBannerDone =>
      'All 12 doors are open: the look and the hat are yours.';

  @override
  String get winterCalendarTitle => 'Gift calendar';

  @override
  String get winterCalendarIntro =>
      'Every day you finish a run opens the next door, and none is lost on a day you don\'t play. Open all 12 and the look and the winter hat are yours for good. Until January 14, all free, no video.';

  @override
  String get winterDoorToday => 'Today';

  @override
  String get winterDoorTomorrow => 'Tomorrow';

  @override
  String get winterGiftKeep => 'Look + hat';

  @override
  String get winterWearLook => 'Wear the winter look';

  @override
  String get winterLookOn => 'Winter look on';

  @override
  String get winterHat => 'Winter hat';

  @override
  String winterDoorOpened(int door) {
    return 'Door $door opened!';
  }

  @override
  String get winterKeptForGood => 'The look and the hat are yours for good!';

  @override
  String get skinGhost => 'Fantôme';

  @override
  String get halloweenTitle => 'Halloween';

  @override
  String get halloweenBody =>
      'Thème Citrouille et skin Fantôme — seulement en octobre.';

  @override
  String get designsBackInOctober => 'De retour en octobre';

  @override
  String get shopFreeTitle => 'Bonus gratuit';

  @override
  String get shopFreeWatch => 'Regarder la vidéo';

  @override
  String shopFreeToday(int left, int total) {
    return 'Aujourd\'hui : $left/$total';
  }

  @override
  String get shopFreeTomorrow => 'De retour demain';

  @override
  String get designsAccessories => 'Accessoires';

  @override
  String get designsBursts => 'Explosions';

  @override
  String get accessoryNone => 'Aucun';

  @override
  String get accessoryCobweb => 'Toile d\'araignée';

  @override
  String get accessorySnowCap => 'Neige';

  @override
  String get accessoryCrown => 'Couronne';

  @override
  String get accessoryFlower => 'Fleur';

  @override
  String get accessorySparkle => 'Éclat';

  @override
  String get accessoryDewdrop => 'Goutte de rosée';

  @override
  String get burstClassic => 'Classique';

  @override
  String get burstConfetti => 'Confettis';

  @override
  String get burstFire => 'Feu';

  @override
  String get burstPixels => 'Pixels';

  @override
  String get burstStars => 'Étoiles';

  @override
  String get burstBubbles => 'Bulles';

  @override
  String bestShareText(String score) {
    return 'Mon nouveau record sur Qubble : $score points ! Tu peux faire mieux ?';
  }

  @override
  String get statsConsentTitle => 'Statistiques et rapports de plantage';

  @override
  String get statsConsentBody =>
      'Qubble peut-il envoyer des statistiques d’utilisation (comme les manches jouées et le modèle de l’appareil) et des rapports de plantage à Google Firebase ? Ils montrent où le jeu plante et ce qu’il faut améliorer. Ton nom du classement n’est jamais inclus. Tu peux modifier ce choix à tout moment dans les paramètres.';

  @override
  String get statsConsentAccept => 'Autoriser';

  @override
  String get statsConsentDecline => 'Ne pas autoriser';

  @override
  String get settingsStats => 'Statistiques et rapports de plantage';

  @override
  String get settingsStatsSubtitle =>
      'Envoyés à Google Firebase seulement si tu l’autorises';

  @override
  String get settingsLicenses => 'Licences';

  @override
  String get leaderboardYou => 'Toi';

  @override
  String get achievementMetricLevel => 'Niveau du joueur';

  @override
  String get achievementMetricPuzzles => 'Puzzles résolus';

  @override
  String get designsClearEffects => 'Effets de ligne';

  @override
  String get clearEffectClassic => 'Classique';

  @override
  String get clearEffectLaser => 'Laser';

  @override
  String get clearEffectBlaze => 'Flammes';

  @override
  String get clearEffectFrost => 'Givre';

  @override
  String get clearEffectLightning => 'Éclair';

  @override
  String get petsTitle => 'Qubbies';

  @override
  String get petNameKiki => 'Kiki';

  @override
  String get petNameBit => 'Bit';

  @override
  String get petNameGlim => 'Glim';

  @override
  String get petNameFrosti => 'Frosti';

  @override
  String get petNameOptik => 'Optik';

  @override
  String get petNameZapp => 'Zapp';

  @override
  String get petNameFunki => 'Funki';

  @override
  String get petNamePrisma => 'Prisma';

  @override
  String get petNamePyra => 'Pyra';

  @override
  String get petsIntro =>
      'Un Qubbie se pose sur ton plateau et survole chaque ligne que tu effaces.';

  @override
  String petsFirstEggAfter(int run) {
    return 'Ton premier œuf arrive après la partie $run — gratuit.';
  }

  @override
  String get petChooseTitle => 'Choisis ton premier Qubbie';

  @override
  String get petChooseBody =>
      'Gratuit. Il éclot pendant que tu joues, puis joue avec toi.';

  @override
  String get petEggHint => 'Efface des lignes pour faire éclore l’œuf.';

  @override
  String petHatchedTitle(String name) {
    return '$name a éclos !';
  }

  @override
  String get petHatchedBody => 'Désormais, il joue avec toi.';

  @override
  String get petInEgg => 'Dans l’œuf';

  @override
  String get petEffectOwn => 'Apporte son propre effet de ligne';

  @override
  String get petEffectYours => 'Vole avec ton effet de ligne';

  @override
  String get petGrows => 'Grandit à chaque ligne que vous effacez ensemble.';

  @override
  String get allClearBanner => 'All clear!';

  @override
  String get gameBeatLabel => 'TO BEAT';

  @override
  String dailyBeatWon(String score) {
    return 'You beat $score points!';
  }

  @override
  String dailyBeatMissed(String score) {
    return 'The score to beat was $score points.';
  }

  @override
  String get homeInviteFriends => 'Invite friends';

  @override
  String get inviteShareText =>
      'Play Qubble with me! A block puzzle with a new challenge every day.';

  @override
  String get inviteCopied => 'Invitation copied to the clipboard';

  @override
  String feedbackRewardNote(String coins) {
    return 'Thank-you for your first feedback: $coins coins, once. You get them as soon as your mail app (or GitHub) opens with your message — the game can\'t see whether you send it.';
  }

  @override
  String feedbackThanksReward(String coins) {
    return 'Thanks! $coins coins for you. Just send the message.';
  }
}

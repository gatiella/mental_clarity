abstract class AppConstants {
  // ── Subscription / RevenueCat ─────────────────────────────────────────────
  static const String proMonthlyId       = 'mental_clarity_pro_monthly';
  static const String proYearlyId        = 'mental_clarity_pro_yearly';

  // ── Free tier limits ──────────────────────────────────────────────────────
  static const int freeHistoryDays       = 30;
  static const int freeInsightPreviewCount = 3;

  // ── Pomodoro defaults ─────────────────────────────────────────────────────
  static const int pomodoroWorkMinutes   = 25;
  static const int pomodoroShortBreak    = 5;
  static const int pomodoroLongBreak     = 15;
  static const int pomodoroLongBreakAfter = 4;

  // ── Notification channel IDs ──────────────────────────────────────────────
  static const String notifChannelDaily  = 'daily_check_in';
  static const String notifChannelTimer  = 'pomodoro_timer';
  static const String notifChannelInsight = 'weekly_insight';

  // ── Secure storage keys ───────────────────────────────────────────────────
  static const String keyOnboardingDone  = 'onboarding_complete';
  static const String keyUserId          = 'user_id';

  // ── Analytics correlation threshold ──────────────────────────────────────
  /// Minimum Pearson r considered worth surfacing as an insight
  static const double correlationThreshold = 0.3;

  // ── Stress scale ──────────────────────────────────────────────────────────
  static const int stressMin = 1;
  static const int stressMax = 10;

  // ── Sleep targets ─────────────────────────────────────────────────────────
  static const double sleepTargetHours = 7.5;
}
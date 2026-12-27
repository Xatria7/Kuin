enum AchievementId {
  firstGame,
  uinSejati,
  noLifeline,
  speedster,
  perfectHard,
  islamic,
  sundanese,
  historian,
  loyal,
  duelWin,
}

class Achievement {
  final AchievementId id;
  final String title;
  final String description;
  final String iconName;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
  });
}

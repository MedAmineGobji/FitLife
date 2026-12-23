/// Message de la conversation avec le coach. Gardé en mémoire seulement.
class CoachMessage {
  const CoachMessage.user(this.text) : isUser = true, exerciseIds = const [];

  const CoachMessage.coach(this.text, [this.exerciseIds = const []])
    : isUser = false;

  final String text;
  final bool isUser;

  /// Exercices de FitLife proposés avec la réponse.
  final List<String> exerciseIds;
}

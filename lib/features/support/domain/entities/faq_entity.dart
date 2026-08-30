class FaqEntity {
  const FaqEntity({
    required this.id,
    required this.question,
    required this.answer,
    this.order = 0,
  });

  final String id;
  final String question;
  final String answer;
  final int order;
}

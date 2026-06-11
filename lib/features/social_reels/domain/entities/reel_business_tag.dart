/// Business tag attached to a reel/post (from API or optimistic feed).
class ReelBusinessTag {
  const ReelBusinessTag({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;
}

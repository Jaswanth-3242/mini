class Post {
  final int postId;
  final String title;
  final String description;
  final bool completed;

  Post({
    required this.postId,
    required this.title,
    required this.description,
    required this.completed,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      postId: json['postId'],
      title: json['title'],
      description: json['description'],
      completed: json['completed'] == 1 || json['completed'] == true,
    );
  }
}
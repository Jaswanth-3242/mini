import 'package:flutter/material.dart';
import 'package:userapp/routes/app_routes.dart';
import '../services/api_service.dart';
import '../models/post.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  List<Post> posts = [];
  bool loading = true;
  String filter = 'all'; // 'all', 'pending', 'completed'

  void fetchPosts() async {
    setState(() => loading = true);
    try {
      List<Post> fetched = await ApiService().fetchPosts();
      setState(() {
        posts = fetched;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchPosts();
  }

  void toggleTask(int postId) async {
    try {
      await ApiService().toggleTaskCompletion(postId);
      fetchPosts();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error toggling task: $e")),
      );
    }
  }

  void deletePost(int postId) async {
    await ApiService().deletePost(postId);
    fetchPosts();
  }

  void logout() async {
    ApiService().logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  List<Post> get filteredPosts {
    if (filter == 'pending') {
      return posts.where((p) => !p.completed).toList();
    } else if (filter == 'completed') {
      return posts.where((p) => p.completed).toList();
    }
    return posts;
  }

  int get pendingCount => posts.where((p) => !p.completed).length;
  int get completedCount => posts.where((p) => p.completed).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Tasks'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchPosts,
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Card
          Container(
            padding: EdgeInsets.all(16),
            margin: EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo.shade400, Colors.indigo.shade600],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Total', posts.length.toString(), Icons.list),
                _buildStatItem(
                    'Pending', pendingCount.toString(), Icons.pending_actions),
                _buildStatItem('Done', completedCount.toString(), Icons.check_circle),
              ],
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                SizedBox(width: 8),
                _buildFilterChip('Pending', 'pending'),
                SizedBox(width: 8),
                _buildFilterChip('Completed', 'completed'),
              ],
            ),
          ),

          SizedBox(height: 8),

          // Task List
          Expanded(
            child: loading
                ? Center(child: CircularProgressIndicator())
                : filteredPosts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.task_alt,
                                size: 80, color: Colors.grey.shade300),
                            SizedBox(height: 16),
                            Text(
                              filter == 'all'
                                  ? 'No tasks yet'
                                  : filter == 'pending'
                                      ? 'No pending tasks'
                                      : 'No completed tasks',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredPosts.length,
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        itemBuilder: (context, index) {
                          final post = filteredPosts[index];
                          return Dismissible(
                            key: Key(post.postId.toString()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              margin: EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 20),
                              alignment: Alignment.centerRight,
                              child: Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (direction) {
                              deletePost(post.postId);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Task deleted")),
                              );
                            },
                            child: Card(
                              margin: EdgeInsets.symmetric(vertical: 4),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                leading: Checkbox(
                                  value: post.completed,
                                  onChanged: (val) => toggleTask(post.postId),
                                  activeColor: Colors.green,
                                ),
                                title: Text(
                                  post.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    decoration: post.completed
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: post.completed
                                        ? Colors.grey.shade500
                                        : Colors.black87,
                                  ),
                                ),
                                subtitle: post.description.isNotEmpty
                                    ? Text(
                                        post.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          decoration: post.completed
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: post.completed
                                              ? Colors.grey.shade400
                                              : Colors.grey.shade700,
                                        ),
                                      )
                                    : null,
                                trailing: IconButton(
                                  icon: Icon(Icons.edit, color: Colors.indigo),
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.editPost,
                                      arguments: post,
                                    ).then((_) => fetchPosts());
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.createPost)
              .then((_) => fetchPosts());
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    bool isSelected = filter == value;
    return Expanded(
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => filter = value);
        },
        selectedColor: Colors.indigo,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}
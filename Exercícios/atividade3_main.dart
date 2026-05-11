import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        userId: json['userId'] ?? 0,
        id: json['id'] ?? 0,
        title: json['title'] ?? '',
        body: json['body'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'id': id,
        'title': title,
        'body': body,
      };

  String toJsonString() => jsonEncode(toMap());

  @override
  String toString() =>
      'Post(id: $id, userId: $userId, title: "$title", body: "$body")';
}

class PostService {
  static const _base = 'jsonplaceholder.typicode.com';
  static const _headers = {'Content-Type': 'application/json'};

  Future<Post> getPost(int id) async {
    final uri = Uri.https(_base, 'posts/$id');
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode == 200) {
      return Post.fromJson(jsonDecode(res.body));
    }
    throw Exception('GET falhou: ${res.statusCode}');
  }

  Future<List<Post>> getPosts() async {
    final uri = Uri.https(_base, 'posts');
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode == 200) {
      final List<dynamic> list = jsonDecode(res.body);
      return list.map((e) => Post.fromJson(e)).toList();
    }
    throw Exception('GET lista falhou: ${res.statusCode}');
  }

  Future<Post> createPost(Post post) async {
    final uri = Uri.https(_base, 'posts');
    final res = await http.post(
      uri,
      headers: _headers,
      body: jsonEncode({
        'userId': post.userId,
        'title': post.title,
        'body': post.body,
      }),
    );
    if (res.statusCode == 201) {
      return Post.fromJson(jsonDecode(res.body));
    }
    throw Exception('POST falhou: ${res.statusCode}');
  }

  Future<Post> updatePost(Post post) async {
    final uri = Uri.https(_base, 'posts/${post.id}');
    final res = await http.put(
      uri,
      headers: _headers,
      body: post.toJsonString(),
    );
    if (res.statusCode == 200) {
      return Post.fromJson(jsonDecode(res.body));
    }
    throw Exception('PUT falhou: ${res.statusCode}');
  }

  Future<void> deletePost(int id) async {
    final uri = Uri.https(_base, 'posts/$id');
    final res = await http.delete(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('DELETE falhou: ${res.statusCode}');
    }
  }
}

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JSONPlaceholder HTTP Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JSONPlaceholder – HTTP'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          isScrollable: true,
          tabs: const [
            Tab(text: 'GET único'),
            Tab(text: 'GET lista'),
            Tab(text: 'POST'),
            Tab(text: 'PUT'),
            Tab(text: 'DELETE'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          GetOneTab(),
          GetListTab(),
          PostTab(),
          PutTab(),
          DeleteTab(),
        ],
      ),
    );
  }
}

class ResultBox extends StatelessWidget {
  final String text;
  final bool isError;

  const ResultBox({super.key, required this.text, this.isError = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError ? Colors.red.shade50 : Colors.green.shade50,
        border: Border.all(
          color: isError ? Colors.red.shade300 : Colors.green.shade300,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SelectableText(
        text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          color: isError ? Colors.red.shade800 : Colors.green.shade900,
        ),
      ),
    );
  }
}

class HttpButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const HttpButton({
    super.key,
    required this.label,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle:
            const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

class GetOneTab extends StatefulWidget {
  const GetOneTab({super.key});

  @override
  State<GetOneTab> createState() => _GetOneTabState();
}

class _GetOneTabState extends State<GetOneTab> {
  final _service = PostService();
  final _idCtrl = TextEditingController(text: '1');
  String _result = '';
  bool _loading = false;
  bool _error = false;

  Future<void> _fetch() async {
    final id = int.tryParse(_idCtrl.text.trim());
    if (id == null) {
      setState(() {
        _result = 'ID inválido.';
        _error = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _result = '';
      _error = false;
    });
    try {
      final post = await _service.getPost(id);
      setState(() => _result = post.toString());
    } catch (e) {
      setState(() {
        _result = e.toString();
        _error = true;
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('GET /posts/:id',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _idCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'ID do post (1–100)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          HttpButton(
            label: 'Buscar Post',
            color: Colors.indigo,
            onPressed: _loading ? null : _fetch,
          ),
          const SizedBox(height: 16),
          if (_loading) const CircularProgressIndicator(),
          if (_result.isNotEmpty) ResultBox(text: _result, isError: _error),
        ],
      ),
    );
  }
}

class GetListTab extends StatefulWidget {
  const GetListTab({super.key});

  @override
  State<GetListTab> createState() => _GetListTabState();
}

class _GetListTabState extends State<GetListTab> {
  final _service = PostService();
  List<Post>? _posts;
  bool _loading = false;
  String _error = '';

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _posts = null;
      _error = '';
    });
    try {
      final posts = await _service.getPosts();
      setState(() => _posts = posts);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('GET /posts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          HttpButton(
            label: 'Listar todos os Posts',
            color: Colors.teal,
            onPressed: _loading ? null : _fetch,
          ),
          const SizedBox(height: 16),
          if (_loading) const CircularProgressIndicator(),
          if (_error.isNotEmpty) ResultBox(text: _error, isError: true),
          if (_posts != null)
            Expanded(
              child: ListView.separated(
                itemCount: _posts!.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, i) {
                  final p = _posts![i];
                  return ListTile(
                    leading: CircleAvatar(child: Text('${p.id}')),
                    title: Text(p.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(p.body,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class PostTab extends StatefulWidget {
  const PostTab({super.key});

  @override
  State<PostTab> createState() => _PostTabState();
}

class _PostTabState extends State<PostTab> {
  final _service = PostService();
  final _userIdCtrl = TextEditingController(text: '1');
  final _titleCtrl = TextEditingController(text: 'Meu novo post');
  final _bodyCtrl = TextEditingController(text: 'Conteúdo do post...');
  String _result = '';
  bool _loading = false;
  bool _error = false;

  Future<void> _post() async {
    final userId = int.tryParse(_userIdCtrl.text.trim()) ?? 1;
    setState(() {
      _loading = true;
      _result = '';
      _error = false;
    });
    try {
      final created = await _service.createPost(Post(
        userId: userId,
        id: 0,
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
      ));
      setState(() => _result = 'Post criado com sucesso!\n$created');
    } catch (e) {
      setState(() {
        _result = e.toString();
        _error = true;
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('POST /posts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _userIdCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'userId', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
                labelText: 'Título', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _bodyCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
                labelText: 'Corpo', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          HttpButton(
            label: 'Criar Post',
            color: Colors.green.shade700,
            onPressed: _loading ? null : _post,
          ),
          const SizedBox(height: 16),
          if (_loading) const CircularProgressIndicator(),
          if (_result.isNotEmpty) ResultBox(text: _result, isError: _error),
        ],
      ),
    );
  }
}

class PutTab extends StatefulWidget {
  const PutTab({super.key});

  @override
  State<PutTab> createState() => _PutTabState();
}

class _PutTabState extends State<PutTab> {
  final _service = PostService();
  final _idCtrl = TextEditingController(text: '1');
  final _userIdCtrl = TextEditingController(text: '1');
  final _titleCtrl = TextEditingController(text: 'Título atualizado');
  final _bodyCtrl = TextEditingController(text: 'Corpo atualizado...');
  String _result = '';
  bool _loading = false;
  bool _error = false;

  Future<void> _put() async {
    final id = int.tryParse(_idCtrl.text.trim());
    if (id == null) {
      setState(() {
        _result = 'ID inválido.';
        _error = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _result = '';
      _error = false;
    });
    try {
      final updated = await _service.updatePost(Post(
        id: id,
        userId: int.tryParse(_userIdCtrl.text.trim()) ?? 1,
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
      ));
      setState(() => _result = 'Post atualizado!\n$updated');
    } catch (e) {
      setState(() {
        _result = e.toString();
        _error = true;
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('PUT /posts/:id',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _idCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'ID do post', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _userIdCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'userId', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
                labelText: 'Título', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _bodyCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
                labelText: 'Corpo', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          HttpButton(
            label: 'Atualizar Post',
            color: Colors.orange.shade700,
            onPressed: _loading ? null : _put,
          ),
          const SizedBox(height: 16),
          if (_loading) const CircularProgressIndicator(),
          if (_result.isNotEmpty) ResultBox(text: _result, isError: _error),
        ],
      ),
    );
  }
}

class DeleteTab extends StatefulWidget {
  const DeleteTab({super.key});

  @override
  State<DeleteTab> createState() => _DeleteTabState();
}

class _DeleteTabState extends State<DeleteTab> {
  final _service = PostService();
  final _idCtrl = TextEditingController(text: '1');
  String _result = '';
  bool _loading = false;
  bool _error = false;

  Future<void> _delete() async {
    final id = int.tryParse(_idCtrl.text.trim());
    if (id == null) {
      setState(() {
        _result = 'ID inválido.';
        _error = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _result = '';
      _error = false;
    });
    try {
      await _service.deletePost(id);
      setState(() => _result = 'Post $id deletado com sucesso! ✓');
    } catch (e) {
      setState(() {
        _result = e.toString();
        _error = true;
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('DELETE /posts/:id',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _idCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'ID do post (1–100)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          HttpButton(
            label: 'Deletar Post',
            color: Colors.red.shade700,
            onPressed: _loading ? null : _delete,
          ),
          const SizedBox(height: 16),
          if (_loading) const CircularProgressIndicator(),
          if (_result.isNotEmpty) ResultBox(text: _result, isError: _error),
        ],
      ),
    );
  }
}

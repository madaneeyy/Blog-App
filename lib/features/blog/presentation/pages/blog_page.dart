import 'package:blog_app/core/common/widget/loader.dart';
import 'package:blog_app/core/theme/app_pallete.dart';
import 'package:blog_app/core/utils/show_snackbar.dart';
import 'package:blog_app/features/blog/presentation/bloc/blog_bloc.dart';
import 'package:blog_app/features/blog/presentation/pages/add_new_blog.dart';
import 'package:blog_app/features/blog/presentation/widgets/blog_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlogPage extends StatefulWidget {
  static route() => MaterialPageRoute(builder: (context) => const BlogPage());
  const BlogPage({super.key});

  @override
  State<BlogPage> createState() => _BlogPageState();
}

class _BlogPageState extends State<BlogPage> {
  static const _cardColors = [
    AppPallete.gradient1,
    AppPallete.gradient2,
    AppPallete.gradient3,
  ];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() => context.read<BlogBloc>().add(BlogFetchAllBlogs());

  Future<void> _openEditor() async {
    final published = await Navigator.push<bool>(
      context,
      AddNewBlogPage.route(),
    );
    if (published == true && mounted) {
      showSnackBar(context, 'Post published');
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blog'),
        actions: [
          IconButton(
            tooltip: 'Write a post',
            onPressed: _openEditor,
            icon: const Icon(CupertinoIcons.add_circled),
          ),
        ],
      ),
      body: BlocConsumer<BlogBloc, BlogState>(
        listener: (context, state) {
          if (state is BlogFailure) {
            showSnackBar(context, state.error);
          }
        },
        builder: (context, state) {
          if (state is BlogLoading || state is BlogInitial) {
            return const Loader();
          }
          if (state is BlogsDisplaySuccess) {
            if (state.blogs.isEmpty) {
              return _Message(
                text: 'No posts yet. Tap + to write the first one.',
                onRetry: _refresh,
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                final bloc = context.read<BlogBloc>();
                _refresh();
                await bloc.stream.firstWhere(
                  (s) => s is BlogsDisplaySuccess || s is BlogFailure,
                );
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: state.blogs.length,
                itemBuilder: (context, index) => BlogCard(
                  blog: state.blogs[index],
                  color: _cardColors[index % _cardColors.length],
                ),
              ),
            );
          }
          return _Message(text: 'Could not load posts.', onRetry: _refresh);
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final VoidCallback onRetry;
  const _Message({required this.text, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Refresh')),
          ],
        ),
      ),
    );
  }
}

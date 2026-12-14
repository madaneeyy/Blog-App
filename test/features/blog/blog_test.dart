import 'dart:io';

import 'package:blog_app/core/theme/error/exceptions.dart';
import 'package:blog_app/features/blog/data/datasources/blog_remote_data_source.dart';
import 'package:blog_app/features/blog/data/models/blog_model.dart';
import 'package:blog_app/features/blog/data/repositories/blog_repository_implementation.dart';
import 'package:blog_app/features/blog/domain/usecases/get_all_blogs.dart';
import 'package:blog_app/features/blog/domain/usecases/upload_blog.dart';
import 'package:blog_app/features/blog/presentation/bloc/blog_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stands in for Supabase and records what the repository asks of it.
class FakeBlogRemoteDataSource implements BlogRemoteDataSource {
  final List<String> calls = [];
  BlogModel? inserted;
  List<BlogModel> stored = [];
  bool failUploads = false;

  @override
  Future<String> uploadBlogImage({
    required File image,
    required BlogModel blog,
  }) async {
    calls.add('image');
    if (failUploads) throw const ServerException('storage is down');
    return 'https://example.com/blog_images/${blog.id}';
  }

  @override
  Future<BlogModel> uploadBlog(BlogModel blog) async {
    calls.add('insert');
    inserted = blog;
    return blog;
  }

  @override
  Future<List<BlogModel>> getAllBlogs() async {
    calls.add('select');
    return stored;
  }
}

BlogModel sampleBlog(String id) => BlogModel(
  id: id,
  posterId: 'user-1',
  title: 'Title $id',
  content: 'Some words',
  imageUrl: 'https://example.com/$id',
  topics: const ['Technology'],
  updatedAt: DateTime.utc(2026, 7, 23),
  posterName: 'Madan',
);

void main() {
  group('BlogModel', () {
    test('reads a row with the joined poster name', () {
      final blog = BlogModel.fromJson({
        'id': 'b1',
        'poster_id': 'u1',
        'title': 'Hello',
        'content': 'Body',
        'image_url': 'https://example.com/b1',
        'topics': ['Science', 'Health'],
        'updated_at': '2026-07-23T10:00:00.000Z',
        'profiles': {'name': 'Madan'},
      });
      expect(blog.posterName, 'Madan');
      expect(blog.topics, ['Science', 'Health']);
      expect(blog.updatedAt, DateTime.utc(2026, 7, 23, 10));
    });

    test('reads a row without the join', () {
      final blog = BlogModel.fromJson({
        'id': 'b1',
        'poster_id': 'u1',
        'title': 'Hello',
        'content': 'Body',
        'image_url': '',
        'topics': null,
        'updated_at': null,
      });
      expect(blog.posterName, isNull);
      expect(blog.topics, isEmpty);
    });

    test('toJson writes only the blogs columns', () {
      expect(sampleBlog('b1').toJson().keys.toSet(), {
        'id',
        'poster_id',
        'title',
        'content',
        'image_url',
        'topics',
        'updated_at',
      });
    });
  });

  group('BlogRepositoryImpl.uploadBlog', () {
    test('uploads the image first and saves its URL with the post', () async {
      final source = FakeBlogRemoteDataSource();
      final result = await BlogRepositoryImpl(source).uploadBlog(
        image: File('cover.jpg'),
        title: 'First post',
        content: 'Hello',
        posterId: 'user-1',
        topics: ['Technology'],
      );

      expect(result.isRight(), isTrue);
      expect(source.calls, ['image', 'insert']);
      expect(
        source.inserted!.imageUrl,
        'https://example.com/blog_images/${source.inserted!.id}',
      );
      expect(source.inserted!.topics, ['Technology']);
    });

    test(
      'returns a failure and saves nothing if the image upload fails',
      () async {
        final source = FakeBlogRemoteDataSource()..failUploads = true;
        final result = await BlogRepositoryImpl(source).uploadBlog(
          image: File('cover.jpg'),
          title: 'First post',
          content: 'Hello',
          posterId: 'user-1',
          topics: ['Technology'],
        );

        expect(result.getLeft().toNullable()!.message, 'storage is down');
        expect(source.calls, ['image']);
      },
    );
  });

  group('BlogBloc', () {
    late FakeBlogRemoteDataSource source;
    late BlogBloc bloc;

    setUp(() {
      source = FakeBlogRemoteDataSource();
      final repository = BlogRepositoryImpl(source);
      bloc = BlogBloc(
        uploadBlog: UploadBlog(repository),
        getAllBlogs: GetAllBlogs(repository),
      );
    });

    tearDown(() => bloc.close());

    test('fetching the feed emits loading, then the posts', () async {
      source.stored = [sampleBlog('b2'), sampleBlog('b1')];
      final states = bloc.stream.take(2).toList();
      bloc.add(BlogFetchAllBlogs());

      final emitted = await states;
      expect(emitted[0], isA<BlogLoading>());
      expect((emitted[1] as BlogsDisplaySuccess).blogs.map((b) => b.id), [
        'b2',
        'b1',
      ]);
    });

    test('a successful upload emits loading, then success', () async {
      final states = bloc.stream.take(2).toList();
      bloc.add(
        BlogUpload(
          posterId: 'user-1',
          title: 'Post',
          content: 'Body',
          image: File('cover.jpg'),
          topics: const ['Sports'],
        ),
      );

      final emitted = await states;
      expect(emitted[0], isA<BlogLoading>());
      expect(emitted[1], isA<BlogUploadSuccess>());
    });

    test('a failed upload emits the error message', () async {
      source.failUploads = true;
      final states = bloc.stream.take(2).toList();
      bloc.add(
        BlogUpload(
          posterId: 'user-1',
          title: 'Post',
          content: 'Body',
          image: File('cover.jpg'),
          topics: const ['Sports'],
        ),
      );

      final emitted = await states;
      expect((emitted[1] as BlogFailure).error, 'storage is down');
    });
  });
}

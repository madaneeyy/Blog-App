import 'dart:io';

import 'package:blog_app/core/common/cubits/cubit/app_user.dart';
import 'package:blog_app/core/common/widget/loader.dart';
import 'package:blog_app/core/theme/app_pallete.dart';
import 'package:blog_app/core/utils/pick_image.dart';
import 'package:blog_app/core/utils/show_snackbar.dart';
import 'package:blog_app/features/blog/presentation/bloc/blog_bloc.dart';
import 'package:blog_app/features/blog/presentation/widgets/blog_editor.dart';
import 'package:blog_app/init_dependencies.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddNewBlogPage extends StatefulWidget {
  /// The editor gets its own BlogBloc, so an upload error here never
  /// replaces the feed underneath. It pops with `true` once the post is saved.
  static MaterialPageRoute<bool> route() => MaterialPageRoute<bool>(
    builder: (context) => BlocProvider(
      create: (_) => serviceLocator<BlogBloc>(),
      child: const AddNewBlogPage(),
    ),
  );
  const AddNewBlogPage({super.key});

  @override
  State<AddNewBlogPage> createState() => _AddNewBlogPageState();
}

class _AddNewBlogPageState extends State<AddNewBlogPage> {
  static const _topics = [
    'Technology',
    'Business',
    'Entertainment',
    'Sports',
    'Health',
    'Science',
  ];

  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  List<String> selectedTopics = [];
  File? image;

  Future<void> selectImage() async {
    final pickedImage = await pickImage();
    if (pickedImage != null) {
      setState(() => image = pickedImage);
    }
  }

  void uploadBlog() {
    final formValid = formKey.currentState!.validate();
    if (image == null) {
      showSnackBar(context, 'Choose a cover image.');
      return;
    }
    if (selectedTopics.isEmpty) {
      showSnackBar(context, 'Pick at least one topic.');
      return;
    }
    if (!formValid) return;

    final userState = context.read<AppUserCubit>().state;
    if (userState is! AppUserLoggedIn) {
      showSnackBar(context, 'Log in again to publish.');
      return;
    }

    context.read<BlogBloc>().add(
      BlogUpload(
        posterId: userState.user.id,
        title: titleController.text.trim(),
        content: contentController.text.trim(),
        image: image!,
        topics: selectedTopics,
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BlogBloc, BlogState>(
      listener: (context, state) {
        if (state is BlogFailure) {
          showSnackBar(context, state.error);
        } else if (state is BlogUploadSuccess) {
          Navigator.pop(context, true);
        }
      },
      builder: (context, state) {
        final uploading = state is BlogLoading;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Add New Blog'),
            actions: [
              IconButton(
                tooltip: 'Publish',
                onPressed: uploading ? null : uploadBlog,
                icon: const Icon(Icons.done_rounded),
              ),
            ],
          ),
          body: uploading
              ? const Loader()
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: selectImage,
                            child: image != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(
                                      image!,
                                      height: 150,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : DottedBorder(
                                    child: const SizedBox(
                                      height: 150,
                                      width: double.infinity,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.folder_open, size: 40),
                                          SizedBox(height: 15),
                                          Text(
                                            'Select your image',
                                            style: TextStyle(fontSize: 15),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 20),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _topics
                                  .map(
                                    (e) => Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            if (selectedTopics.contains(e)) {
                                              selectedTopics.remove(e);
                                            } else {
                                              selectedTopics.add(e);
                                            }
                                          });
                                        },
                                        child: Chip(
                                          label: Text(e),
                                          color: selectedTopics.contains(e)
                                              ? const WidgetStatePropertyAll(
                                                  AppPallete.gradient1,
                                                )
                                              : null,
                                          side: selectedTopics.contains(e)
                                              ? null
                                              : const BorderSide(
                                                  color: AppPallete.borderColor,
                                                ),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          BlogEditor(
                            controller: titleController,
                            hintText: 'Enter blog title...',
                          ),
                          const SizedBox(height: 10),
                          BlogEditor(
                            controller: contentController,
                            hintText: 'Enter blog content...',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

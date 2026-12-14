# Blog App

A blogging app built with Flutter and Supabase. Users sign up, stay logged in between launches, and write posts with a cover image, a title, body text and topics.

The project is also my practice ground for clean architecture in Flutter: each feature is split into data, domain and presentation layers, state is handled with BLoC, and dependencies are wired with get_it.

## Features

- Sign up and log in with email and password (Supabase Auth); the session is kept between launches
- Write a post with a cover image from the gallery, one or more topics, a title and body text
- The post's image goes to Supabase Storage and the post to Postgres, with clear errors if either fails
- A feed of every post, newest first, with topics and reading time; pull down to refresh
- Open a post to read it in full, with the author's name and date

## Tech stack

- **Flutter** and **Dart** (SDK ^3.8.1)
- **Supabase**: authentication, Postgres tables and storage for images (`supabase_flutter`)
- **flutter_bloc**: `AuthBloc` for sign-up and log-in, `AppUserCubit` for the signed-in user, `BlogBloc` for publishing and the feed
- **get_it** for dependency injection
- **fpdart** `Either` types, so use cases return a failure or a result instead of throwing
- **image_picker**, **dotted_border** and **uuid** for the post editor

## Project structure

```
lib/
├── core/                       shared code
│   ├── common/                 app-wide user cubit, User entity, loader
│   ├── theme/                  colours, theme, errors, use case base class
│   └── utils/                  image picker, snackbar
├── features/
│   ├── auth/
│   │   ├── data/               Supabase data source, models, repository implementation
│   │   ├── domain/             repository contract, use cases (sign up, log in, current user)
│   │   └── presentation/       AuthBloc, log-in and sign-up pages
│   └── blog/
│       ├── data/               Supabase data source for posts and images, BlogModel
│       ├── domain/             Blog entity, repository contract, use cases (upload, get all)
│       └── presentation/       BlogBloc, feed, post viewer, new-post editor
├── init_dependencies.dart      get_it setup
└── main.dart
```

The presentation layer only talks to use cases, use cases only talk to repository contracts, and only the data layer knows about Supabase. Swapping the back end means rewriting the data sources, not the screens.

## Running it

You need the Flutter SDK and a free Supabase project.

1. Clone the repository and install packages:

   ```bash
   git clone https://github.com/madaneeyy/Blog-App.git
   cd Blog-App
   flutter pub get
   ```

2. Create a free project at [supabase.com](https://supabase.com), open its SQL editor and run [`supabase/schema.sql`](supabase/schema.sql). It creates the `profiles` and `blogs` tables, the trigger that fills `profiles` on sign-up, the public `blog_images` bucket and Row Level Security rules, so anyone can read posts but users can only publish and edit as themselves.

3. Put your project URL and anon key in `lib/core/theme/secrets/app_secrets.dart`.

4. Run the app:

   ```bash
   flutter run
   ```

## Tests

```bash
flutter test
```

The tests cover reading posts from Supabase rows, the upload order (image first, then the post with the image's URL), the bloc's states for the feed and for publishing, and the reading-time and date helpers. A fake data source stands in for Supabase, so they run offline.

## Author

Madan Pandey · [GitHub](https://github.com/madaneeyy) · [madan-pandey.com.np](https://madan-pandey.com.np)

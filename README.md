# Blog App

A blogging app built with Flutter and Supabase. Users sign up, stay logged in between launches, and write posts with a cover image, a title, body text and topics.

The project is also my practice ground for clean architecture in Flutter: each feature is split into data, domain and presentation layers, state is handled with BLoC, and dependencies are wired with get_it.

## Status

Work in progress.

| Part | State |
|---|---|
| Sign up and log in with email and password (Supabase Auth) | Done |
| Keeping the user logged in across app restarts | Done |
| Loading the user's profile from a `profiles` table | Done |
| Post editor: cover image from the gallery, topic chips, title and body | Done (UI) |
| Uploading a post and its image to Supabase | Data layer written, not yet connected to the editor |
| Feed of published posts | Next |

## Tech stack

- **Flutter** and **Dart** (SDK ^3.8.1)
- **Supabase**: authentication, Postgres tables and storage for images (`supabase_flutter`)
- **flutter_bloc**: `AuthBloc` for sign-up and log-in, `AppUserCubit` for the signed-in user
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
│       ├── domain/             Blog entity, repository contract
│       └── presentation/       blog page, new-post editor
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

2. In Supabase, create:
   - a `profiles` table with `id` (uuid, matching `auth.users.id`) and `name`, filled from the sign-up metadata, for example with a trigger on `auth.users`;
   - a `blogs` table with `id`, `poster_id`, `title`, `content`, `image_url`, `topics` (text array) and `updated_at`;
   - a public storage bucket called `blog_images`.

   Turn on Row Level Security for both tables, so users can only change their own rows.

3. Put your project URL and anon key in `lib/core/theme/secrets/app_secrets.dart`.

4. Run the app:

   ```bash
   flutter run
   ```

## Author

Madan Pandey · [GitHub](https://github.com/madaneeyy) · [madan-pandey.com.np](https://madan-pandey.com.np)

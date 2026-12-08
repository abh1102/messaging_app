# Saanbit

Native Flutter login and signup screens for Android and iOS, built with GetX.

## Structure

- `lib/app/` contains app setup, dependency bindings, and named routes.
- `lib/core/` contains shared theme and design tokens.
- `lib/features/auth/domain/` contains framework-independent auth form validation.
- `lib/features/auth/presentation/` contains GetX state and auth screens/widgets.
- `lib/features/home/presentation/` contains the mobile four-tab shell.
- `lib/features/settings/domain/` defines the Settings section model.
- `lib/features/settings/presentation/controllers/` contains Settings search
  and navigation state.
- `lib/features/settings/presentation/pages/` contains the Settings screen and
  section detail screen.

Login and signup currently validate their forms and continue to the home shell
in demo mode; no account is authenticated or created until an API is connected.
Password recovery, username search, and chat/call/update data integrations are
planned for later phases.

## App launcher icon

The Android and iOS launcher icons use `assets/images/app_launcher_icon.png`.
Regenerate platform icons after changing it with `dart run flutter_launcher_icons`.
# messaging_app

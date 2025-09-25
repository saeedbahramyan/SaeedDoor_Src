
Saeed Door - Flutter source (ready for Codemagic)

Contents:
- lib/main.dart       (app source)
- pubspec.yaml        (dependencies)
- assets/door_icon.png
- codemagic.yaml      (runs `flutter create .` on Codemagic if android/ missing)

How to use:
1) Upload this ZIP to GitHub as the repository contents (extract and commit files to repo root).
2) In Codemagic, connect your GitHub repo and start a build. codemagic.yaml will ensure platform folders exist.
3) After build completes, download the APK from Artifacts (app-debug.apk).

Notes:
- The app settings (IP, port, lamp timer) are stored using shared_preferences.
- Endpoints used by app (default) are:
  http://<IP>:<PORT>/door1/open
  http://<IP>:<PORT>/door2/open
  http://<IP>:<PORT>/lamp?time=<seconds>

- You can change base IP/port in Settings screen in the app.

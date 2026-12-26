# Publishing a version

1. Replace the files in `publish/`: `MeowCast_Setup_vX_Y.msi`, `MeowCast_vX_Y.exe` (the bare program), `MeowCast_Portable_vX_Y.zip`, and `notes.txt` with one short change per line (the app shows the first three).
2. Push to `main`. Windows tests the update from the previous release, and only then is the release published.

# Lumora: Milestone 1 (free-tier edition)

```
lumora/
├── app/        Flutter app
├── server/     Node/Express API (PIN, Monnify, webhook), hosted free on Render
├── firestore.rules, firestore.indexes.json, firebase.json   (deployed with Firebase CLI, free Spark plan)
└── .github/workflows/build-apk.yml                          (builds the APK on GitHub, free)
```

Firebase is used for Phone Auth + Firestore only (both work on the free Spark plan).
All money logic runs on the server, which verifies the Firebase login token on every request.

# lab2_mobileprogramming

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Security rules questions

**(a) Why is presence in Realtime Database and profiles in Firestore?**
Presence is a tiny value that changes many times per session and needs `onDisconnect()`, which only Realtime Database offers (the server itself marks you offline when the connection drops), while profiles are structured documents that we sort and query (`orderBy('name')`), which is what Firestore is built for.

**(b) Which line stops traveler A from editing traveler B's profile, and what could A do without it?**
The line `&& request.auth.uid == userId` in `firestore.rules` only lets the signed-in uid write the document whose id is that same uid; without it A could overwrite B's document (simply putting B's id in the `userId` field to pass the other check), changing B's name, phone and travel style or impersonating B in the buddies list.

## Chat rules question

The chat rule only allows reading or creating messages when `request.auth.uid in chatId.split('_')`, and since the chat id is made of exactly the two travelers' uids, a third traveler's uid is never part of it, so every read or write they attempt is denied.

# Personal tour purchases: Firestore access

Personal purchases use this owner-scoped path:

`groups/{groupId}/projects/tour/events/{eventId}/personalExpenses/{userId}/items/{expenseId}`

The `personalExpenses/{userId}` document holds the owner ID and update time, so it appears in the Firestore console. Purchases are in its `items` subcollection. The deployed Firestore rules need to allow only the signed-in owner to read and write both levels. Add this match inside the existing `/databases/{database}/documents` block:

```text
match /groups/{groupId}/projects/tour/events/{eventId}/personalExpenses/{userId} {
  allow read, write: if request.auth != null && request.auth.uid == userId;

  match /items/{expenseId} {
    allow read, write: if request.auth != null && request.auth.uid == userId;
  }
}
```

Review any broader matching rules too. Firestore grants access when **any** matching rule allows it, so an unrestricted recursive rule would still expose these documents. The app's repository path keeps personal purchases out of the shared expense and payment collections; this owner rule provides server-side privacy.

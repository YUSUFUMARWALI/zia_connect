# Firebase activation checklist

Production Firestore is disabled. No deploy has been made.

## Before activation (owner approval required)
- Create production Firebase project or enable production Firestore.
- Deploy firestore.rules and firestore.indexes.json.
- Deploy Cloud Functions.
- Configure FCM and payment provider if approved.
- Create a trusted super_admin account.
- Rotate emulator secrets; never use demo credentials.

## Current emulator setup
- Firestore 8088, Auth 9098, Functions 5002.
- Project IDs: demo-zia-rules, demo-zia-integration, zia-connect-airport.

## Status
BLOCKED: production Firebase not activated.

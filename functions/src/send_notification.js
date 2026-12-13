// Staff notification send workflow.
//
// The callable in index.js only wires the Firebase services into this module.
// The emulator integration tests call the same function with a fake messaging
// object, so the whole workflow runs against a real Firestore emulator without
// sending a real push notification.
//
// The result reports `accepted` and `failed` sends. It never reports
// `delivered`.

const { HttpsError } = require('firebase-functions/v2/https');
const { FieldValue } = require('firebase-admin/firestore');

const { normaliseRoles, can } = require('./roles');
const {
  validateNotification,
  buildMessage,
  planDispatch,
  summariseSend,
} = require('./notifications');

const MAX_BROADCAST = 200;

/// Reads the passenger's notification choices.
///
/// The app stores them in `users/{uid}/notification_preferences/prefs`. A
/// profile-level `preferences.notifications` map from an older build is still
/// accepted, so a passenger does not lose a switched-off topic.
async function loadPreferences(firestore, uid, profile) {
  const doc = await firestore
    .collection('users')
    .doc(uid)
    .collection('notification_preferences')
    .doc('prefs')
    .get();
  if (doc.exists) {
    const data = doc.data() ?? {};
    return {
      flightUpdates: data.flightUpdates !== false,
      announcements: data.announcements !== false,
      requestUpdates: data.requestUpdates !== false,
    };
  }

  const legacy = profile?.preferences?.notifications;
  if (legacy && typeof legacy === 'object') {
    return {
      flightUpdates: legacy.flightUpdates !== false,
      announcements: legacy.announcements !== false,
      requestUpdates: legacy.requestUpdates !== false,
    };
  }
  return null;
}

async function writeAudit({ firestore, action, target, detail, caller }) {
  await firestore.collection('audit_logs').add({
    action,
    target,
    detail: detail ?? '',
    staffUid: caller.uid,
    staffEmail: caller.token?.email ?? '',
    at: FieldValue.serverTimestamp(),
  });
}

/**
 * Sends one staff notification.
 *
 * @param {object} input
 * @param {{auth?: object, data?: object}} input.request Callable request.
 * @param {object} input.firestore Admin Firestore.
 * @param {{sendEach: Function}} input.messaging Admin Messaging.
 * @returns {Promise<{ok: boolean, accepted: number, failed: number, skipped: number, truncated: boolean}>}
 */
async function sendPassengerNotificationWork({ request, firestore, messaging }) {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Sign in with a staff account.');
  }
  if (!can(normaliseRoles(request.auth.token?.roles), 'manageAnnouncements')) {
    throw new HttpsError('permission-denied', 'permission-denied');
  }

  const check = validateNotification(request.data);
  if (!check.ok) {
    throw new HttpsError('invalid-argument', check.error);
  }
  const { title, body, topic, destination, audience } = check.value;

  const uids =
    audience === 'all'
      ? (await firestore.collection('users').limit(MAX_BROADCAST).get()).docs.map(
          (doc) => doc.id,
        )
      : audience;

  const tokensByUid = {};
  const preferencesByUid = {};
  for (const uid of uids) {
    const [devices, profile] = await Promise.all([
      firestore.collection('users').doc(uid).collection('devices').get(),
      firestore.collection('users').doc(uid).get(),
    ]);
    tokensByUid[uid] = devices.docs.map((doc) => doc.id);
    const preferences = await loadPreferences(firestore, uid, profile.data());
    if (preferences) preferencesByUid[uid] = preferences;
  }

  const plan = planDispatch({ tokensByUid, preferencesByUid, topic });
  const sentAt = Date.now();
  const messages = plan.recipients.map((recipient) =>
    buildMessage({ token: recipient.token, title, body, destination, topic, sentAt }),
  );

  const responses = [];
  if (messages.length > 0) {
    const batch = await messaging.sendEach(messages);
    batch.responses.forEach((response, index) => {
      responses.push({
        ok: response.success,
        code: response.error?.code,
        token: plan.recipients[index].token,
      });
    });
  }

  const summary = summariseSend({ planned: plan.recipients.length, responses });

  // Remove tokens the provider says are dead, so the next send does not retry
  // them. A cleanup failure is logged, not hidden.
  for (const token of summary.invalidTokens) {
    const owner = plan.recipients.find((item) => item.token === token);
    if (!owner) continue;
    try {
      await firestore
        .collection('users')
        .doc(owner.uid)
        .collection('devices')
        .doc(token)
        .delete();
    } catch (error) {
      console.error('token cleanup failed', error);
    }
  }

  const record = {
    title,
    body,
    topic,
    destination,
    audience,
    accepted: summary.accepted,
    failed: summary.failed,
    skipped: plan.skipped,
    truncated: audience === 'all' && uids.length === MAX_BROADCAST,
    staffUid: request.auth.uid,
    staffEmail: request.auth.token?.email ?? '',
    sentAt: FieldValue.serverTimestamp(),
  };
  await firestore.collection('notifications').add(record);

  try {
    await writeAudit({
      firestore,
      action: 'send-notification',
      target: topic,
      detail: `${summary.accepted} accepted, ${summary.failed} failed`,
      caller: request.auth,
    });
  } catch (error) {
    console.error('audit write failed', error);
  }

  return {
    ok: true,
    accepted: summary.accepted,
    failed: summary.failed,
    skipped: plan.skipped.length,
    truncated: record.truncated,
  };
}

module.exports = { sendPassengerNotificationWork, loadPreferences, MAX_BROADCAST };

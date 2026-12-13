// Notification planning for the trusted backend.
//
// Pure logic only, so the tests run offline without Firebase. The callable in
// index.js sends the messages and records the result. Nothing here says a
// notification was delivered: an accepted send is not a delivery receipt.

const DESTINATIONS = ['updates', 'flights', 'requests', 'support', 'home'];

/// Topics a passenger can switch off. Keys match the stored preferences.
const TOPICS = ['flightUpdates', 'announcements', 'requestUpdates'];

const MAX_TITLE = 120;
const MAX_BODY = 500;
const MAX_RECIPIENTS = 500;

/**
 * Checks one staff notification request.
 *
 * @returns {{ok: boolean, error?: string, value?: object}}
 */
function validateNotification(input) {
  if (!input || typeof input !== 'object') {
    return { ok: false, error: 'payload-missing' };
  }

  const title = typeof input.title === 'string' ? input.title.trim() : '';
  const body = typeof input.body === 'string' ? input.body.trim() : '';
  const topic = input.topic;
  const destination = input.destination;

  if (title.length === 0 || title.length > MAX_TITLE) {
    return { ok: false, error: 'title-invalid' };
  }
  if (body.length === 0 || body.length > MAX_BODY) {
    return { ok: false, error: 'body-invalid' };
  }
  if (!TOPICS.includes(topic)) {
    return { ok: false, error: 'topic-unknown' };
  }
  if (!DESTINATIONS.includes(destination)) {
    return { ok: false, error: 'destination-unknown' };
  }

  const audience = input.audience ?? 'all';
  if (audience !== 'all') {
    if (!Array.isArray(audience) || audience.length === 0) {
      return { ok: false, error: 'audience-invalid' };
    }
    if (audience.length > MAX_RECIPIENTS) {
      return { ok: false, error: 'audience-too-large' };
    }
    if (audience.some((uid) => typeof uid !== 'string' || uid.length === 0)) {
      return { ok: false, error: 'audience-invalid' };
    }
  }

  return {
    ok: true,
    value: { title, body, topic, destination, audience },
  };
}

/// Builds one FCM message. Data values are strings.
function buildMessage({ token, title, body, destination, topic, sentAt }) {
  return {
    token,
    notification: { title, body },
    data: {
      destination: `${destination}`,
      topic: `${topic}`,
      sentAt: `${sentAt ?? ''}`,
    },
    android: { priority: 'high' },
    apns: { payload: { aps: { sound: 'default' } } },
  };
}

/**
 * Decides who gets the message.
 *
 * A passenger without a token, with the topic switched off, or with a token
 * that another account already claimed is skipped with a reason. Duplicate
 * tokens are sent once.
 *
 * @param {{tokensByUid: object, preferencesByUid: object, topic: string}} input
 * @returns {{recipients: Array<{uid: string, token: string}>, skipped: Array<{uid: string, reason: string}>}}
 */
function planDispatch({ tokensByUid, preferencesByUid, topic }) {
  const recipients = [];
  const skipped = [];
  const seen = new Set();

  for (const uid of Object.keys(tokensByUid ?? {})) {
    const tokens = (tokensByUid[uid] ?? []).filter(
      (token) => typeof token === 'string' && token.length > 0,
    );
    if (tokens.length === 0) {
      skipped.push({ uid, reason: 'no-token' });
      continue;
    }

    const preferences = preferencesByUid?.[uid];
    if (preferences && preferences[topic] === false) {
      skipped.push({ uid, reason: 'disabled' });
      continue;
    }

    for (const token of tokens) {
      if (seen.has(token)) {
        skipped.push({ uid, reason: 'duplicate-token' });
        continue;
      }
      seen.add(token);
      recipients.push({ uid, token });
    }
  }

  return { recipients, skipped };
}

/// Maps an FCM error code to what the backend should do next.
function classifySendError(code) {
  const value = `${code ?? ''}`;
  if (
    value === 'messaging/registration-token-not-registered' ||
    value === 'messaging/invalid-registration-token' ||
    value === 'messaging/invalid-argument'
  ) {
    return 'invalid-token';
  }
  if (value === 'messaging/quota-exceeded' || value === 'messaging/internal-error') {
    return 'retry';
  }
  return 'permanent';
}

/**
 * Counts a send batch.
 *
 * The result reports `accepted` and `failed`. It never reports `delivered`,
 * because a send request is not proof that the device showed the message.
 */
function summariseSend({ responses = [], planned = 0 }) {
  let accepted = 0;
  let failed = 0;
  const invalidTokens = [];

  for (const item of responses) {
    if (item?.ok) {
      accepted += 1;
      continue;
    }
    failed += 1;
    if (classifySendError(item?.code) === 'invalid-token' && item?.token) {
      invalidTokens.push(item.token);
    }
  }

  const notAttempted = Math.max(0, planned - responses.length);
  return { accepted, failed, invalidTokens, notAttempted };
}

module.exports = {
  DESTINATIONS,
  TOPICS,
  validateNotification,
  buildMessage,
  planDispatch,
  classifySendError,
  summariseSend,
};

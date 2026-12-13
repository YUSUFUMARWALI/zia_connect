const test = require('node:test');
const assert = require('node:assert/strict');

const {
  validateNotification,
  buildMessage,
  planDispatch,
  classifySendError,
  summariseSend,
  TOPICS,
  DESTINATIONS,
} = require('../src/notifications');

const valid = {
  title: 'Gate change',
  body: 'Flight P4712 now leaves from gate 3.',
  topic: 'flightUpdates',
  destination: 'flights',
};

test('accepts a valid staff notification request', () => {
  const result = validateNotification(valid);
  assert.equal(result.ok, true);
  assert.equal(result.value.audience, 'all');
  assert.equal(result.value.title, 'Gate change');
});

test('refuses an empty title or body', () => {
  assert.deepEqual(validateNotification({ ...valid, title: '  ' }), {
    ok: false,
    error: 'title-invalid',
  });
  assert.deepEqual(validateNotification({ ...valid, body: '' }), {
    ok: false,
    error: 'body-invalid',
  });
});

test('refuses a title or body over the limit', () => {
  assert.equal(validateNotification({ ...valid, title: 'x'.repeat(121) }).error, 'title-invalid');
  assert.equal(validateNotification({ ...valid, body: 'x'.repeat(501) }).error, 'body-invalid');
});

test('refuses an unknown topic or destination', () => {
  assert.equal(validateNotification({ ...valid, topic: 'ads' }).error, 'topic-unknown');
  assert.equal(validateNotification({ ...valid, destination: 'admin' }).error, 'destination-unknown');
});

test('every topic and destination has a name', () => {
  assert.deepEqual(TOPICS, ['flightUpdates', 'announcements', 'requestUpdates']);
  assert.deepEqual(DESTINATIONS, ['updates', 'flights', 'requests', 'support', 'home']);
});

test('accepts a named audience and refuses an empty one', () => {
  assert.equal(validateNotification({ ...valid, audience: ['uid-a'] }).ok, true);
  assert.equal(validateNotification({ ...valid, audience: [] }).error, 'audience-invalid');
  assert.equal(validateNotification({ ...valid, audience: [42] }).error, 'audience-invalid');
});

test('refuses an audience over the batch limit', () => {
  const audience = Array.from({ length: 501 }, (_, i) => `uid-${i}`);
  assert.equal(validateNotification({ ...valid, audience }).error, 'audience-too-large');
});

test('builds a message with string data only', () => {
  const message = buildMessage({
    token: 'tok-a',
    title: 'Gate change',
    body: 'Gate 3',
    destination: 'flights',
    topic: 'flightUpdates',
    sentAt: 1700000000000,
  });
  assert.equal(message.token, 'tok-a');
  assert.equal(message.data.destination, 'flights');
  assert.equal(message.data.sentAt, '1700000000000');
  assert.equal(typeof message.data.topic, 'string');
});

test('skips a passenger without a token', () => {
  const plan = planDispatch({
    tokensByUid: { 'uid-a': [] },
    preferencesByUid: {},
    topic: 'announcements',
  });
  assert.equal(plan.recipients.length, 0);
  assert.deepEqual(plan.skipped, [{ uid: 'uid-a', reason: 'no-token' }]);
});

test('skips a passenger who switched the topic off', () => {
  const plan = planDispatch({
    tokensByUid: { 'uid-a': ['tok-a'] },
    preferencesByUid: { 'uid-a': { announcements: false } },
    topic: 'announcements',
  });
  assert.equal(plan.recipients.length, 0);
  assert.deepEqual(plan.skipped, [{ uid: 'uid-a', reason: 'disabled' }]);
});

test('sends when the preference is missing or on', () => {
  const plan = planDispatch({
    tokensByUid: { 'uid-a': ['tok-a'], 'uid-b': ['tok-b'] },
    preferencesByUid: { 'uid-b': { announcements: true } },
    topic: 'announcements',
  });
  assert.deepEqual(plan.recipients, [
    { uid: 'uid-a', token: 'tok-a' },
    { uid: 'uid-b', token: 'tok-b' },
  ]);
  assert.equal(plan.skipped.length, 0);
});

test('sends a shared token once', () => {
  const plan = planDispatch({
    tokensByUid: { 'uid-a': ['tok-same'], 'uid-b': ['tok-same'] },
    preferencesByUid: {},
    topic: 'announcements',
  });
  assert.equal(plan.recipients.length, 1);
  assert.deepEqual(plan.skipped, [{ uid: 'uid-b', reason: 'duplicate-token' }]);
});

test('classifies an invalid token so the backend can delete it', () => {
  assert.equal(
    classifySendError('messaging/registration-token-not-registered'),
    'invalid-token',
  );
  assert.equal(classifySendError('messaging/invalid-registration-token'), 'invalid-token');
  assert.equal(classifySendError('messaging/quota-exceeded'), 'retry');
  assert.equal(classifySendError('messaging/unknown'), 'permanent');
});

test('counts accepted and failed sends but never claims delivery', () => {
  const summary = summariseSend({
    planned: 3,
    responses: [
      { ok: true },
      { ok: false, code: 'messaging/registration-token-not-registered', token: 'tok-x' },
    ],
  });
  assert.equal(summary.accepted, 1);
  assert.equal(summary.failed, 1);
  assert.equal(summary.notAttempted, 1);
  assert.deepEqual(summary.invalidTokens, ['tok-x']);
  assert.equal('delivered' in summary, false);
});

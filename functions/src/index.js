// Trusted staff operations for ZIA Connect.
//
// NOT DEPLOYED. Deploy needs explicit approval, the Blaze plan and a service
// account. Run `npm install` in this folder first, then
// `firebase deploy --only functions`.
//
// The callable functions check the caller's own token on the server. The
// browser cannot set a role, and neither function trusts a role sent by the
// client.

const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

const {
  normaliseRoles,
  can,
  assignRolePlan,
  revokeRolePlan,
} = require('./roles');
const { getMessaging } = require('firebase-admin/messaging');
const { sendPassengerNotificationWork } = require('./send_notification');
const { redeemQrPass } = require('./qr_redeem');

initializeApp();

const REGION = 'africa-south1';

function callerRoles(request) {
  return normaliseRoles(request.auth?.token?.roles);
}

async function loadClaims(uid) {
  const user = await getAuth().getUser(uid);
  return user.customClaims ?? {};
}

async function writeAudit({ action, target, detail, caller }) {
  await getFirestore().collection('audit_logs').add({
    action,
    target,
    detail: detail ?? '',
    staffUid: caller.uid,
    staffEmail: caller.token.email ?? '',
    at: FieldValue.serverTimestamp(),
  });
}

exports.assignStaffRole = onCall({ region: REGION }, async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Sign in with a staff account.');
  }

  const targetUid = `${request.data?.targetUid ?? ''}`.trim();
  const requestedRole = `${request.data?.role ?? ''}`.trim();
  if (!targetUid) {
    throw new HttpsError('invalid-argument', 'A target account is required.');
  }

  const existingClaims = await loadClaims(targetUid);
  const plan = assignRolePlan({
    callerUid: request.auth.uid,
    callerRoles: callerRoles(request),
    targetUid,
    requestedRole,
    existingClaims,
  });

  if (!plan.ok) {
    throw new HttpsError(
      plan.error === 'unknown-role' ? 'invalid-argument' : 'permission-denied',
      plan.error,
    );
  }

  await getAuth().setCustomUserClaims(targetUid, plan.claims);
  await getFirestore()
    .collection('staff_roles')
    .doc(targetUid)
    .set(
      {
        roles: plan.claims.roles,
        updatedBy: request.auth.uid,
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

  try {
    await writeAudit({
      action: 'assign-role',
      target: `users/${targetUid}`,
      detail: requestedRole,
      caller: request.auth,
    });
  } catch (error) {
    // The role change already succeeded. Report it instead of hiding it.
    console.error('audit write failed', error);
  }

  return { ok: true, role: requestedRole };
});

exports.revokeStaffRole = onCall({ region: REGION }, async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Sign in with a staff account.');
  }

  const targetUid = `${request.data?.targetUid ?? ''}`.trim();
  if (!targetUid) {
    throw new HttpsError('invalid-argument', 'A target account is required.');
  }

  const existingClaims = await loadClaims(targetUid);
  const plan = revokeRolePlan({
    callerUid: request.auth.uid,
    callerRoles: callerRoles(request),
    targetUid,
    existingClaims,
  });

  if (!plan.ok) {
    throw new HttpsError('permission-denied', plan.error);
  }

  if (!can(callerRoles(request), 'manageStaff')) {
    throw new HttpsError('permission-denied', 'permission-denied');
  }

  await getAuth().setCustomUserClaims(targetUid, plan.claims);
  await getFirestore().collection('staff_roles').doc(targetUid).set(
    {
      roles: [],
      updatedBy: request.auth.uid,
      updatedAt: FieldValue.serverTimestamp(),
    },
    { merge: true },
  );

  try {
    await writeAudit({
      action: 'revoke-role',
      target: `users/${targetUid}`,
      caller: request.auth,
    });
  } catch (error) {
    console.error('audit write failed', error);
  }

  return { ok: true };
});

// ----------------------------------------------------------- notifications
// Sends one staff notification. The caller must carry a staff role on the
// server token. The result reports `accepted` and `failed` sends only. It
// never claims that a passenger saw the message.
exports.sendPassengerNotification = onCall({ region: REGION }, (request) =>
  sendPassengerNotificationWork({
    request,
    firestore: getFirestore(),
    messaging: getMessaging(),
  }),
);

// ------------------------------------------------------------------ QR pass
// Redeems a scanned pass. The client cannot write the pass state: only this
// function changes it, inside one transaction, after the signature, owner,
// issuer, expiry and nonce checks pass.
exports.redeemQrPass = onCall({ region: REGION }, async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Sign in to redeem a pass.');
  }

  const secret = process.env.QR_SIGNING_SECRET ?? '';
  if (secret.length < 16) {
    throw new HttpsError('failed-precondition', 'qr-secret-missing');
  }

  const payload = request.data?.payload;
  if (!payload || typeof payload.id !== 'string') {
    throw new HttpsError('invalid-argument', 'payload-missing');
  }

  const firestore = getFirestore();
  const passRef = firestore.collection('qr_passes').doc(payload.id);
  const passDoc = await passRef.get();
  const pass = passDoc.exists
    ? { ownerUid: passDoc.data().ownerUid, issuer: passDoc.data().issuer, status: passDoc.data().status }
    : null;

  let redemption = null;
  const store = {
    claimNonce: async ({ nonce, record }) => {
      const nonceRef = firestore.collection('qr_redeem_nonces').doc(nonce);
      return firestore.runTransaction(async (tx) => {
        const existing = await tx.get(nonceRef);
        if (existing.exists) return { ok: false, error: 'replay-refused' };

        tx.create(nonceRef, {
          nonce,
          passId: record.passId,
          ownerUid: record.ownerUid,
          redeemedAt: FieldValue.serverTimestamp(),
          redeemedBy: request.auth.uid,
        });
        tx.update(passRef, {
          status: 'redeemed',
          redeemedAt: FieldValue.serverTimestamp(),
          redeemedBy: request.auth.uid,
        });
        tx.create(firestore.collection('qr_redemptions').doc(), {
          passId: record.passId,
          ownerUid: record.ownerUid,
          nonce,
          staffUid: request.auth.uid,
          at: FieldValue.serverTimestamp(),
        });
        return { ok: true };
      });
    },
  };

  const result = await redeemQrPass({
    payload,
    secret,
    now: Date.now(),
    expectedOwnerUid: request.auth.uid,
    // Only a pass this airport issued may be redeemed here.
    expectedIssuerId: process.env.QR_ISSUER_ID ?? 'zia-airport',
    pass,
    store,
  });

  if (!result.ok) {
    throw new HttpsError('permission-denied', result.error);
  }
  redemption = result.redemption;

  return { ok: true, passId: redemption.passId, redeemedAt: redemption.redeemedAt };
});

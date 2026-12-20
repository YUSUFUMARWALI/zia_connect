// ZIA Connect - emulator integration tests for support requests and paging.
//
// Runs the app's real queries against the Firestore emulator with the real
// `firestore.rules`. No npm package and no deployed resource are used.
//
// Start the emulator first (separate terminal):
//   firebase emulators:start --only firestore --project demo-zia-rules
// Then run:
//   FIRESTORE_EMULATOR_PORT=8088 node tool/security/integration_test.mjs

const PROJECT = process.env.RULES_TEST_PROJECT ?? 'demo-zia-rules';
const PORT = process.env.FIRESTORE_EMULATOR_PORT ?? '8088';
const HOST = process.env.FIRESTORE_EMULATOR_HOST ?? `127.0.0.1:${PORT}`;
const BASE = `http://${HOST}/v1/projects/${PROJECT}/databases/(default)/documents`;
const DOC_PREFIX = `projects/${PROJECT}/databases/(default)/documents`;

const b64 = (value) => Buffer.from(JSON.stringify(value)).toString('base64url');

function token(uid, claims = {}) {
  const now = Math.floor(Date.now() / 1000);
  const payload = {
    iss: `https://securetoken.google.com/${PROJECT}`,
    aud: PROJECT,
    iat: now,
    exp: now + 3600,
    auth_time: now,
    sub: uid,
    user_id: uid,
    firebase: { identities: {}, sign_in_provider: 'password' },
    ...claims,
  };
  return `${b64({ alg: 'HS256', typ: 'JWT' })}.${b64(payload)}.${b64('signature')}`;
}

async function call(path, { method = 'GET', as = null, body } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (as === 'admin') headers.Authorization = 'Bearer owner';
  else if (as) headers.Authorization = `Bearer ${token(as.uid, as.claims ?? {})}`;

  const response = await fetch(`${BASE}${path}`, {
    method,
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  return { status: response.status, text };
}

/// Runs a structured query, which is what the dashboard repository sends.
async function query(structuredQuery, as) {
  const headers = { 'Content-Type': 'application/json' };
  if (as === 'admin') headers.Authorization = 'Bearer owner';
  else if (as) headers.Authorization = `Bearer ${token(as.uid, as.claims ?? {})}`;

  const response = await fetch(`${BASE}:runQuery`, {
    method: 'POST',
    headers,
    body: JSON.stringify({ structuredQuery }),
  });
  const text = await response.text();
  let rows = [];
  try {
    const parsed = JSON.parse(text);
    rows = Array.isArray(parsed) ? parsed : [];
  } catch {
    rows = [];
  }
  const docs = rows
    .filter((row) => row.document)
    .map((row) => {
      const name = row.document.name;
      return { id: name.slice(name.lastIndexOf('/') + 1), fields: row.document.fields ?? {} };
    });
  return { status: response.status, rows, docs, text };
}

const S = (value) => ({ stringValue: value });
const B = (value) => ({ booleanValue: value });
const T = (value) => ({ timestampValue: value });
const I = (value) => ({ integerValue: value });

async function seed(path, fields, as = 'admin') {
  const index = path.lastIndexOf('/');
  const collection = path.slice(0, index);
  const id = path.slice(index + 1);
  const mask = Object.keys(fields)
    .map((field) => `updateMask.fieldPaths=${field}`)
    .join('&');
  const response = await call(`/${collection}/${id}?${mask}`, {
    method: 'PATCH',
    as,
    body: { fields },
  });
  if (response.status !== 200) {
    throw new Error(`seed failed for ${path}: ${response.status} ${response.text}`);
  }
}

async function createWithServerTime(path, fields, as, transforms = ['createdAt', 'updatedAt']) {
  return call(':commit', {
    method: 'POST',
    as,
    body: {
      writes: [
        {
          update: { name: `${DOC_PREFIX}/${path}`, fields },
          updateTransforms: transforms.map((fieldPath) => ({
            fieldPath,
            setToServerValue: 'REQUEST_TIME',
          })),
        },
      ],
    },
  });
}

const results = [];

function check(name, ok, detail = '') {
  results.push({ name, ok });
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${ok || !detail ? '' : `\n      ${detail}`}`);
}

function expectAllowed(name, response) {
  check(name, response.status < 300, `${response.status} ${response.text.slice(0, 200)}`);
}

function expectDenied(name, response) {
  check(name, response.status === 403, `${response.status} ${response.text.slice(0, 200)}`);
}

const passengerA = { uid: 'uid-a' };
const passengerB = { uid: 'uid-b' };
const staff = { uid: 'staff-1', claims: { role: 'staff', roles: ['super_admin'] } };
const supportUser = { uid: 'ps-1', claims: { roles: ['passenger_services'] } };

const supportFields = (ownerUid, reference, subject, extra = {}) => ({
  ownerUid: S(ownerUid),
  reference: S(reference),
  category: S('baggage'),
  subject: S(subject),
  description: S('My black bag was not on the belt at 14:00.'),
  contactPhone: S('08011111111'),
  status: S('submitted'),
  ...extra,
});

const equal = (fieldPath, value) => ({
  fieldFilter: { field: { fieldPath }, op: 'EQUAL', value },
});

async function main() {
  const reset = await fetch(
    `http://${HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: 'DELETE' },
  );
  if (!reset.ok) throw new Error(`reset failed: ${reset.status}`);

  // ---------------------------------------------------------- support flow
  // The app writes the reference as the document id.
  expectAllowed(
    'passenger submits a support request',
    await createWithServerTime(
      'support_requests/ZIA-M9K2QX4T-7QX4',
      supportFields('uid-a', 'ZIA-M9K2QX4T-7QX4', 'Bag did not arrive'),
      passengerA,
    ),
  );
  expectAllowed(
    'passenger submits a second request with another reference',
    await createWithServerTime(
      'support_requests/ZIA-M9K2QX4T-8AAA',
      supportFields('uid-a', 'ZIA-M9K2QX4T-8AAA', 'Wheelchair request'),
      passengerA,
    ),
  );
  expectDenied(
    'the same reference cannot be used twice',
    await createWithServerTime(
      'support_requests/ZIA-M9K2QX4T-7QX4',
      supportFields('uid-a', 'ZIA-M9K2QX4T-7QX4', 'Bag did not arrive'),
      passengerA,
    ),
  );
  expectDenied(
    'passenger cannot overwrite an existing request',
    await createWithServerTime(
      'support_requests/ZIA-M9K2QX4T-7QX4',
      supportFields('uid-a', 'ZIA-M9K2QX4T-7QX4', 'Changed'),
      passengerA,
    ),
  );
  expectDenied(
    'a request without a subject is refused',
    await createWithServerTime(
      'support_requests/ZIA-M9K2QX4T-9BBB',
      supportFields('uid-a', 'ZIA-M9K2QX4T-9BBB', ''),
      passengerA,
    ),
  );
  expectDenied(
    'a request with a long subject is refused',
    await createWithServerTime(
      'support_requests/ZIA-M9K2QX4T-9CCC',
      supportFields('uid-a', 'ZIA-M9K2QX4T-9CCC', 'x'.repeat(121)),
      passengerA,
    ),
  );
  expectDenied(
    'a request with a short description is refused',
    await createWithServerTime(
      'support_requests/ZIA-M9K2QX4T-9EEE',
      supportFields('uid-a', 'ZIA-M9K2QX4T-9EEE', 'Short description', {
        description: S('Too short'),
      }),
      passengerA,
    ),
  );
  expectDenied(
    'a request with an unknown category is refused',
    await createWithServerTime(
      'support_requests/ZIA-M9K2QX4T-9DDD',
      supportFields('uid-a', 'ZIA-M9K2QX4T-9DDD', 'Refund', { category: S('refund') }),
      passengerA,
    ),
  );

  // Passenger history: the app query is ownerUid == uid, newest first.
  const history = await query(
    {
      from: [{ collectionId: 'support_requests' }],
      where: equal('ownerUid', S('uid-a')),
      orderBy: [{ field: { fieldPath: 'createdAt' }, direction: 'DESCENDING' }],
      limit: 50,
    },
    passengerA,
  );
  expectAllowed('passenger reads own support history', history);
  check(
    'passenger history holds only their requests',
    history.docs.length === 2 && history.docs.every((doc) => doc.fields.ownerUid?.stringValue === 'uid-a'),
    `got ${history.docs.length} rows`,
  );

  const foreign = await query(
    {
      from: [{ collectionId: 'support_requests' }],
      where: equal('ownerUid', S('uid-a')),
      limit: 50,
    },
    passengerB,
  );
  expectDenied('another passenger cannot list those requests', foreign);

  expectDenied(
    'another passenger cannot read one request',
    await call('/support_requests/ZIA-M9K2QX4T-7QX4', { as: passengerB }),
  );
  expectAllowed(
    'staff reads the support request',
    await call('/support_requests/ZIA-M9K2QX4T-7QX4', { as: staff }),
  );
  expectAllowed(
    'staff moves the request to review',
    await call('/support_requests/ZIA-M9K2QX4T-7QX4?updateMask.fieldPaths=status', {
      method: 'PATCH',
      as: staff,
      body: { fields: { status: S('in_review') } },
    }),
  );
  expectAllowed(
    'passenger services resolves the request',
    await call('/support_requests/ZIA-M9K2QX4T-7QX4?updateMask.fieldPaths=status', {
      method: 'PATCH',
      as: supportUser,
      body: { fields: { status: S('resolved') } },
    }),
  );
  expectDenied(
    'staff cannot set an unknown status',
    await call('/support_requests/ZIA-M9K2QX4T-7QX4?updateMask.fieldPaths=status', {
      method: 'PATCH',
      as: staff,
      body: { fields: { status: S('archived') } },
    }),
  );
  expectDenied(
    'passenger cannot change their own status',
    await call('/support_requests/ZIA-M9K2QX4T-8AAA?updateMask.fieldPaths=status', {
      method: 'PATCH',
      as: passengerA,
      body: { fields: { status: S('closed') } },
    }),
  );
  expectDenied(
    'staff cannot change the passenger subject',
    await call('/support_requests/ZIA-M9K2QX4T-7QX4?updateMask.fieldPaths=subject', {
      method: 'PATCH',
      as: staff,
      body: { fields: { subject: S('Changed by staff') } },
    }),
  );

  // Private staff note.
  const note = {
    collection: S('support_requests'),
    requestId: S('ZIA-M9K2QX4T-7QX4'),
    note: S('Call the passenger about the bag tag.'),
    staffUid: S('staff-1'),
    staffEmail: S('staff@zia.example'),
  };
  expectAllowed(
    'staff writes a private note',
    await createWithServerTime(
      'staff_notes/support_requests_ZIA-M9K2QX4T-7QX4',
      note,
      staff,
      ['updatedAt'],
    ),
  );
  expectAllowed(
    'staff reads the private note',
    await call('/staff_notes/support_requests_ZIA-M9K2QX4T-7QX4', { as: staff }),
  );
  expectDenied(
    'passenger cannot read the private note',
    await call('/staff_notes/support_requests_ZIA-M9K2QX4T-7QX4', { as: passengerA }),
  );
  expectDenied(
    'passenger cannot list staff notes',
    await call('/staff_notes', { as: passengerA }),
  );
  expectDenied(
    'a staff note with a missing field is refused',
    await createWithServerTime(
      'staff_notes/broken',
      { ...note, staffEmail: undefined },
      staff,
      ['updatedAt'],
    ),
  );

  // ------------------------------------------------------------- paging
  // Seven requests for one passenger with distinct times.
  for (let index = 0; index < 7; index += 1) {
    const stamp = `2026-12-0${index + 1}T00:00:00Z`;
    await seed(`support_requests/ZIA-PAGE-${index}`, {
      ...supportFields('uid-a', `ZIA-PAGE-${index}`, `Paging subject ${index}`),
      createdAt: T(stamp),
      updatedAt: T(stamp),
    });
  }

  const pageQuery = (limit, startAt) => ({
    from: [{ collectionId: 'support_requests' }],
    where: equal('ownerUid', S('uid-a')),
    orderBy: [{ field: { fieldPath: 'createdAt' }, direction: 'DESCENDING' }],
    limit,
    ...(startAt
      ? { startAt: { before: false, values: [{ timestampValue: startAt }] } }
      : {}),
  });

  const pageSize = 3;
  const first = await query(pageQuery(pageSize + 1), passengerA);
  expectAllowed('dashboard reads the first page', first);
  check('first page has pageSize + 1 rows', first.docs.length === pageSize + 1, `got ${first.docs.length}`);
  const firstIds = first.docs.slice(0, pageSize).map((doc) => doc.id);
  const firstCursor = first.docs[pageSize - 1].fields.createdAt.timestampValue;

  const second = await query(pageQuery(pageSize + 1, firstCursor), passengerA);
  expectAllowed('dashboard reads the next page', second);
  const secondRows = second.docs.filter((doc) => doc.fields.createdAt.timestampValue !== firstCursor);
  check('next page starts after the cursor', secondRows.length > 0, `got ${secondRows.length}`);
  const secondIds = secondRows.slice(0, pageSize).map((doc) => doc.id);
  check(
    'pages do not repeat a record',
    firstIds.every((id) => !secondIds.includes(id)),
    `${firstIds.join(',')} / ${secondIds.join(',')}`,
  );
  const secondCursor = secondRows[pageSize - 1].fields.createdAt.timestampValue;

  const third = await query(pageQuery(pageSize + 1, secondCursor), passengerA);
  expectAllowed('dashboard reads the last page', third);
  const thirdRows = third.docs.filter((doc) => doc.fields.createdAt.timestampValue !== secondCursor);
  check('last page has no extra row', thirdRows.length <= pageSize, `got ${thirdRows.length}`);
  const allIds = [...firstIds, ...secondIds, ...thirdRows.map((doc) => doc.id)];
  check('every record appears once', new Set(allIds).size === allIds.length, allIds.join(','));

  // A passenger with no requests yet. The query filters on their own uid, so
  // the rules accept it and the server returns an empty page.
  const emptyUser = { uid: 'uid-empty' };
  const empty = await query(
    {
      from: [{ collectionId: 'support_requests' }],
      where: equal('ownerUid', S('uid-empty')),
      orderBy: [{ field: { fieldPath: 'createdAt' }, direction: 'DESCENDING' }],
      limit: pageSize + 1,
    },
    emptyUser,
  );
  expectAllowed('empty collection returns an empty page', empty);
  check('empty page has no rows', empty.docs.length === 0);

  // Prefix search, the same shape the dashboard sends.
  const search = await query(
    {
      from: [{ collectionId: 'support_requests' }],
      where: {
        compositeFilter: {
          op: 'AND',
          filters: [
            equal('ownerUid', S('uid-a')),
            {
              fieldFilter: {
                field: { fieldPath: 'subject' },
                op: 'GREATER_THAN_OR_EQUAL',
                value: S('Paging subject 1'),
              },
            },
            {
              fieldFilter: {
                field: { fieldPath: 'subject' },
                op: 'LESS_THAN_OR_EQUAL',
                value: S('Paging subject 1\uf8ff'),
              },
            },
          ],
        },
      },
      orderBy: [{ field: { fieldPath: 'subject' }, direction: 'ASCENDING' }],
      limit: pageSize + 1,
    },
    passengerA,
  );
  expectAllowed('dashboard runs a prefix search', search);
  check(
    'prefix search returns the matching subject only',
    search.docs.length === 1 && search.docs[0].id === 'ZIA-PAGE-1',
    search.docs.map((doc) => doc.id).join(','),
  );

  // Filtered collection, the shape the arrivals and departures tab sends.
  await seed('flights/arr-1', {
    direction: S('arrivals'),
    flightNumber: S('P4700'),
    createdAt: T('2026-12-01T00:00:00Z'),
  });
  await seed('flights/arr-2', {
    direction: S('arrivals'),
    flightNumber: S('P4701'),
    createdAt: T('2026-12-02T00:00:00Z'),
  });
  await seed('flights/dep-1', {
    direction: S('departures'),
    flightNumber: S('P4800'),
    createdAt: T('2026-12-03T00:00:00Z'),
  });
  const filtered = await query(
    {
      from: [{ collectionId: 'flights' }],
      where: equal('direction', S('arrivals')),
      orderBy: [{ field: { fieldPath: 'createdAt' }, direction: 'DESCENDING' }],
      limit: pageSize + 1,
    },
    passengerA,
  );
  expectAllowed('filtered page is readable', filtered);
  check(
    'filter keeps only arrivals',
    filtered.docs.length === 2 && filtered.docs.every((doc) => doc.fields.direction.stringValue === 'arrivals'),
    filtered.docs.map((doc) => `${doc.id}:${doc.fields.direction.stringValue}`).join(','),
  );

  // Authorization on the staff list queries.
  const staffList = await query(
    {
      from: [{ collectionId: 'support_requests' }],
      orderBy: [{ field: { fieldPath: 'createdAt' }, direction: 'DESCENDING' }],
      limit: 26,
    },
    staff,
  );
  expectAllowed('staff lists support requests', staffList);

  const passengerList = await query(
    {
      from: [{ collectionId: 'support_requests' }],
      orderBy: [{ field: { fieldPath: 'createdAt' }, direction: 'DESCENDING' }],
      limit: 26,
    },
    passengerA,
  );
  expectDenied('passenger cannot list every support request', passengerList);

  const unauthList = await query({
    from: [{ collectionId: 'support_requests' }],
    limit: 26,
  });
  expectDenied('signed-out user cannot list support requests', unauthList);

  // ------------------------------------------------ passenger workflows
  const passengerP = { uid: 'uid-p1' };
  const passengerQ = { uid: 'uid-p2' };
  const profileFields = (uid, fullName) => ({
    uid: S(uid),
    fullName: S(fullName),
    email: S(`${uid}@example.com`),
    phone: S('08012345678'),
    role: S('passenger'),
    emailVerified: B(false),
  });

  expectAllowed(
    'passenger creates own profile',
    await createWithServerTime('users/uid-p1', profileFields('uid-p1', 'Passenger One'), passengerP),
  );
  expectDenied(
    'passenger cannot create a profile for another passenger',
    await createWithServerTime('users/uid-p2', profileFields('uid-p2', 'Passenger Two'), passengerP),
  );
  expectAllowed(
    'passenger reads own profile',
    await call('/users/uid-p1', { as: passengerP }),
  );
  expectDenied(
    'another passenger cannot read that profile',
    await call('/users/uid-p1', { as: passengerQ }),
  );
  expectAllowed(
    'passenger updates own phone number',
    await call('/users/uid-p1?updateMask.fieldPaths=phone', {
      method: 'PATCH',
      as: passengerP,
      body: { fields: { phone: S('08099999999') } },
    }),
  );
  expectDenied(
    'passenger cannot change own role',
    await call('/users/uid-p1?updateMask.fieldPaths=role', {
      method: 'PATCH',
      as: passengerP,
      body: { fields: { role: S('staff') } },
    }),
  );
  expectAllowed(
    'passenger saves language and appearance on the profile',
    await call('/users/uid-p1?updateMask.fieldPaths=preferences', {
      method: 'PATCH',
      as: passengerP,
      body: {
        fields: {
          preferences: {
            mapValue: {
              fields: {
                languageCode: S('ha'),
                themeMode: S('dark'),
              },
            },
          },
        },
      },
    }),
  );
  expectDenied(
    'another passenger cannot change those settings',
    await call('/users/uid-p1?updateMask.fieldPaths=preferences', {
      method: 'PATCH',
      as: passengerQ,
      body: { fields: { preferences: { mapValue: { fields: { languageCode: S('en') } } } } },
    }),
  );

  // Published airport information: readable by any signed-in passenger only.
  await seed('announcements/ann-1', {
    title: S('Runway works'),
    body: S('Use the west gate.'),
    category: S('notice'),
    publishedAt: T('2026-12-01T00:00:00Z'),
  });
  await seed('airport_services/svc-1', {
    name: S('Information desk'),
    category: S('information'),
    location: S('Departure hall'),
    description: S('Ask airport staff for help.'),
    order: I(1),
  });
  await seed('hotels/h-verified', {
    name: S('Airport View Hotel'),
    address: S('Gusau'),
    verified: B(true),
  });
  await seed('hotels/h-unverified', {
    name: S('Unverified Lodge'),
    address: S('Gusau'),
    verified: B(false),
  });
  await seed('transport_providers/tp-verified', {
    name: S('City Taxi'),
    vehicleCategory: S('Taxi'),
    verified: B(true),
  });

  const announcements = await query(
    {
      from: [{ collectionId: 'announcements' }],
      orderBy: [{ field: { fieldPath: 'publishedAt' }, direction: 'DESCENDING' }],
      limit: 50,
    },
    passengerP,
  );
  expectAllowed('passenger lists published announcements', announcements);
  check(
    'announcement list returns the published record',
    announcements.docs.length === 1 && announcements.docs[0].id === 'ann-1',
    announcements.docs.map((doc) => doc.id).join(','),
  );
  expectDenied(
    'signed-out user cannot read announcements',
    await call('/announcements/ann-1'),
  );
  expectDenied(
    'passenger cannot publish an announcement',
    await call('/announcements/ann-2?updateMask.fieldPaths=title', {
      method: 'PATCH',
      as: passengerP,
      body: { fields: { title: S('Changed') } },
    }),
  );
  expectAllowed(
    'passenger reads airport services',
    await query({ from: [{ collectionId: 'airport_services' }], limit: 200 }, passengerP),
  );
  const verifiedHotels = await query(
    {
      from: [{ collectionId: 'hotels' }],
      where: equal('verified', B(true)),
      limit: 50,
    },
    passengerP,
  );
  expectAllowed('passenger lists verified hotels', verifiedHotels);
  check(
    'hotel list keeps only verified hotels',
    verifiedHotels.docs.length === 1 && verifiedHotels.docs[0].id === 'h-verified',
    verifiedHotels.docs.map((doc) => doc.id).join(','),
  );
  expectAllowed(
    'passenger lists verified transport providers',
    await query(
      {
        from: [{ collectionId: 'transport_providers' }],
        where: equal('verified', B(true)),
        limit: 50,
      },
      passengerP,
    ),
  );
  const readMark = (as) =>
    call('/users/uid-p1/announcement_reads/ann-1?updateMask.fieldPaths=readAt', {
      method: 'PATCH',
      as,
      body: { fields: { readAt: T('2026-12-02T00:00:00Z') } },
    });
  expectAllowed(
    'passenger records an announcement read mark',
    await readMark(passengerP),
  );
  expectDenied(
    'another passenger cannot write that read mark',
    await readMark(passengerQ),
  );

  // Accommodation request: create, own history, isolation, staff status.
  expectAllowed(
    'passenger submits an accommodation request',
    await createWithServerTime(
      'accommodation_requests/acc-p1',
      {
        ownerUid: S('uid-p1'),
        reference: S('ACC-P1'),
        status: S('submitted'),
        hotelId: S('h-verified'),
        hotelName: S('Airport View Hotel'),
        checkIn: T('2026-12-20T00:00:00Z'),
        checkOut: T('2026-12-22T00:00:00Z'),
        rooms: I(1),
        guests: I(2),
        contactName: S('Passenger One'),
        contactPhone: S('08012345678'),
        contactEmail: S(''),
        notes: S(''),
      },
      passengerP,
    ),
  );
  const ownAccommodation = await query(
    {
      from: [{ collectionId: 'accommodation_requests' }],
      where: equal('ownerUid', S('uid-p1')),
      limit: 20,
    },
    passengerP,
  );
  expectAllowed('passenger lists own accommodation requests', ownAccommodation);
  check(
    'accommodation history holds only own request',
    ownAccommodation.docs.length === 1 && ownAccommodation.docs[0].id === 'acc-p1',
    ownAccommodation.docs.map((doc) => doc.id).join(','),
  );
  expectDenied(
    'another passenger cannot read that accommodation request',
    await call('/accommodation_requests/acc-p1', { as: passengerQ }),
  );
  expectDenied(
    'passenger cannot accept their own accommodation request',
    await call('/accommodation_requests/acc-p1?updateMask.fieldPaths=status', {
      method: 'PATCH',
      as: passengerP,
      body: { fields: { status: S('accepted') } },
    }),
  );
  expectAllowed(
    'passenger services accepts the accommodation request',
    await call('/accommodation_requests/acc-p1?updateMask.fieldPaths=status', {
      method: 'PATCH',
      as: supportUser,
      body: { fields: { status: S('accepted') } },
    }),
  );

  // Transport request: create, own history, isolation.
  expectAllowed(
    'passenger submits a transport request',
    await createWithServerTime(
      'transport_requests/trp-p1',
      {
        ownerUid: S('uid-p1'),
        reference: S('TRP-P1'),
        status: S('submitted'),
        providerId: S('tp-verified'),
        providerName: S('City Taxi'),
        pickup: S('Arrival hall'),
        destination: S('Gusau city centre'),
        passengers: I(1),
        pickupTime: T('2026-12-20T10:00:00Z'),
        contactName: S('Passenger One'),
        contactPhone: S('08012345678'),
        notes: S(''),
      },
      passengerP,
    ),
  );
  expectAllowed(
    'passenger lists own transport requests',
    await query(
      {
        from: [{ collectionId: 'transport_requests' }],
        where: equal('ownerUid', S('uid-p1')),
        limit: 20,
      },
      passengerP,
    ),
  );
  expectDenied(
    'another passenger cannot read that transport request',
    await call('/transport_requests/trp-p1', { as: passengerQ }),
  );
  expectDenied(
    'passenger cannot create a transport request for another owner',
    await createWithServerTime(
      'transport_requests/trp-p2',
      {
        ownerUid: S('uid-p2'),
        reference: S('TRP-P2'),
        status: S('submitted'),
        providerId: S('tp-verified'),
        providerName: S('City Taxi'),
        pickup: S('Arrival hall'),
        destination: S('Gusau city centre'),
        passengers: I(1),
        pickupTime: T('2026-12-20T10:00:00Z'),
        contactName: S('Passenger One'),
        contactPhone: S('08012345678'),
        notes: S(''),
      },
      passengerP,
    ),
  );

  // Lost-and-found report: create, own list, isolation.
  expectAllowed(
    'passenger submits a lost-and-found report',
    await createWithServerTime(
      'lost_found_reports/lf-p1',
      {
        ownerUid: S('uid-p1'),
        reference: S('LF-P1'),
        type: S('lost'),
        category: S('documents'),
        description: S('A brown wallet with a student card.'),
        location: S('Departure hall'),
        incidentDate: T('2026-12-18T00:00:00Z'),
        contactName: S('Passenger One'),
        contactPhone: S('08012345678'),
        contactEmail: S(''),
        status: S('submitted'),
      },
      passengerP,
    ),
  );
  const ownReports = await query(
    {
      from: [{ collectionId: 'lost_found_reports' }],
      where: equal('ownerUid', S('uid-p1')),
      limit: 20,
    },
    passengerP,
  );
  expectAllowed('passenger lists own lost-and-found reports', ownReports);
  check(
    'lost-and-found list holds the own report',
    ownReports.docs.length === 1 && ownReports.docs[0].id === 'lf-p1',
    ownReports.docs.map((doc) => doc.id).join(','),
  );
  expectDenied(
    'another passenger cannot read that lost-and-found report',
    await call('/lost_found_reports/lf-p1', { as: passengerQ }),
  );

  // Notification preferences and device token for the signed-in passenger.
  expectAllowed(
    'passenger saves notification preferences',
    await createWithServerTime(
      'users/uid-p1/notification_preferences/prefs',
      {
        flightUpdates: B(true),
        announcements: B(false),
        requestUpdates: B(true),
      },
      passengerP,
      ['updatedAt'],
    ),
  );
  expectAllowed(
    'passenger reads own notification preferences',
    await call('/users/uid-p1/notification_preferences/prefs', { as: passengerP }),
  );
  expectDenied(
    'another passenger cannot read those notification preferences',
    await call('/users/uid-p1/notification_preferences/prefs', { as: passengerQ }),
  );
  const saveToken = (token, as) =>
    call(
      `/users/uid-p1/devices/${token}?updateMask.fieldPaths=token&updateMask.fieldPaths=platform&updateMask.fieldPaths=updatedAt`,
      {
        method: 'PATCH',
        as,
        body: {
          fields: {
            token: S(token),
            platform: S('android'),
            updatedAt: T('2026-12-02T00:00:00Z'),
          },
        },
      },
    );
  expectAllowed('passenger saves own device token', await saveToken('tok-p1', passengerP));
  expectDenied(
    'another passenger cannot save a device token for that account',
    await saveToken('tok-p2', passengerQ),
  );
  expectAllowed(
    'passenger removes own device token on sign out',
    await call('/users/uid-p1/devices/tok-p1', { method: 'DELETE', as: passengerP }),
  );
}

try {
  await main();
} catch (error) {
  console.error('Test run stopped:', error.message);
  process.exitCode = 2;
}

const failed = results.filter((item) => !item.ok);
console.log(`\n${results.length - failed.length} passed, ${failed.length} failed`);
if (failed.length > 0) {
  process.exitCode = 1;
}

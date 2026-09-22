/**
 * AC Techs — Firebase Setup Script
 * Creates admin and technician users in Firebase Auth + Firestore.
 *
 * Prerequisites:
 *   1. Enable Email/Password auth in Firebase Console:
 *      https://console.firebase.google.com/project/<project>/authentication/providers
 *   2. Generate a Firebase service account key and save it as:
 *      scripts/service-account.json
 *   3. Supply project-scoped credentials through environment variables rather than
 *      hardcoded seeds in source control.
 *
 * Usage:
 *   cd scripts
 *   export FIREBASE_PROJECT_ID=actechs-d415e
 *   export AC_TECHS_ADMIN_EMAIL=admin@actechs.pk
 *   export AC_TECHS_ADMIN_PASSWORD='Admin@123'
 *   export AC_TECHS_TECH1_EMAIL=tech1@actechs.pk
 *   export AC_TECHS_TECH1_PASSWORD='Tech1@123'
 *   export AC_TECHS_TECH2_EMAIL=tech2@actechs.pk
 *   export AC_TECHS_TECH2_PASSWORD='Tech2@123'
 *   export AC_TECHS_TECH3_EMAIL=tech3@actechs.pk
 *   export AC_TECHS_TECH3_PASSWORD='Tech3@123'
 *   node setup_users.js
 */

const admin = require('firebase-admin');
const path = require('path');

const projectId = process.env.FIREBASE_PROJECT_ID || 'actechs-d415e';
const serviceAccountPath = path.join(__dirname, 'service-account.json');

const users = [
  {
    key: 'AC_TECHS_ADMIN',
    email: process.env.AC_TECHS_ADMIN_EMAIL,
    password: process.env.AC_TECHS_ADMIN_PASSWORD,
    displayName: 'Admin User',
    role: 'admin',
    language: 'en',
  },
  {
    key: 'AC_TECHS_TECH1',
    email: process.env.AC_TECHS_TECH1_EMAIL,
    password: process.env.AC_TECHS_TECH1_PASSWORD,
    displayName: 'Ahmad Khan',
    role: 'technician',
    language: 'ur',
  },
  {
    key: 'AC_TECHS_TECH2',
    email: process.env.AC_TECHS_TECH2_EMAIL,
    password: process.env.AC_TECHS_TECH2_PASSWORD,
    displayName: 'Ali Raza',
    role: 'technician',
    language: 'en',
  },
  {
    key: 'AC_TECHS_TECH3',
    email: process.env.AC_TECHS_TECH3_EMAIL,
    password: process.env.AC_TECHS_TECH3_PASSWORD,
    displayName: 'Omar Al-Farouq',
    role: 'technician',
    language: 'ar',
  },
];

function validateConfig() {
  const missing = users.filter((user) => !user.email || !user.password);

  if (missing.length > 0) {
    const names = missing.map((user) => user.key).join(', ');
    console.error('❌ Missing required environment variables for: ' + names);
    console.error('   Set AC_TECHS_ADMIN_EMAIL / AC_TECHS_ADMIN_PASSWORD and the technician equivalents before running this script.');
    console.error('   Do not commit default passwords in source control.');
    process.exit(1);
  }

  for (const user of users) {
    if (user.password.length < 8) {
      console.error(`❌ ${user.key} password is too short for Firebase Auth.`);
      process.exit(1);
    }
  }
}

try {
  const serviceAccount = require(serviceAccountPath);
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
    projectId,
  });
} catch (e) {
  console.error('❌ Missing service-account.json!');
  console.error(`   Download from: https://console.firebase.google.com/project/${projectId}/settings/serviceaccounts/adminsdk`);
  console.error('   Save as: scripts/service-account.json');
  process.exit(1);
}

const auth = admin.auth();
const db = admin.firestore();

async function createUser(userData) {
  try {
    let userRecord;
    try {
      userRecord = await auth.getUserByEmail(userData.email);
      console.log(`  ⚡ User ${userData.email} already exists (${userRecord.uid})`);
    } catch (e) {
      if (e.code === 'auth/user-not-found') {
        userRecord = await auth.createUser({
          email: userData.email,
          password: userData.password,
          displayName: userData.displayName,
          emailVerified: true,
        });
        console.log(`  ✅ Created auth user: ${userData.email} (${userRecord.uid})`);
      } else {
        throw e;
      }
    }

    const userDoc = {
      uid: userRecord.uid,
      name: userData.displayName,
      email: userData.email,
      role: userData.role,
      isActive: true,
      language: userData.language,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    await db.collection('users').doc(userRecord.uid).set(userDoc, { merge: true });
    console.log(`  ✅ Firestore doc created for ${userData.email} (role: ${userData.role})`);

    return userRecord;
  } catch (error) {
    console.error(`  ❌ Failed for ${userData.email}:`, error.message);
    return null;
  }
}

async function main() {
  validateConfig();

  console.log('\n🚀 AC Techs — Firebase User Setup\n');
  console.log(`Project: ${projectId}`);
  console.log('Using credentials from environment variables; no default passwords are stored in the repo.\n');

  for (const user of users) {
    console.log(`📧 ${user.email} (${user.role}):`);
    await createUser(user);
    console.log('');
  }

  console.log('✅ Setup complete!');
  console.log('');
  process.exit(0);
}

main().catch(console.error);

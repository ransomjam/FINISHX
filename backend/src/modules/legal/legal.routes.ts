import { Router, Request, Response } from 'express';

export const legalRouter = Router();

const pageShell = (title: string, bodyHtml: string): string => `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${title} — FinishX</title>
  <style>
    :root { color-scheme: dark; }
    body {
      margin: 0;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Inter, sans-serif;
      background: #041311;
      color: #e6f4f1;
      line-height: 1.65;
    }
    main {
      max-width: 760px;
      margin: 0 auto;
      padding: 40px 20px 72px;
    }
    h1 { color: #2be4a8; margin-bottom: 8px; }
    h2 { color: #ffffff; margin-top: 28px; font-size: 1.2rem; }
    p, li { color: #b9d3cd; }
    .meta { color: #7fa59c; font-size: 0.9rem; margin-bottom: 28px; }
    .card {
      background: #0a201c;
      border: 1px solid #163b34;
      border-radius: 14px;
      padding: 20px 22px;
      margin: 20px 0;
    }
    a { color: #2be4a8; }
  </style>
</head>
<body>
  <main>
    ${bodyHtml}
  </main>
</body>
</html>`;

legalRouter.get('/privacy', (_req: Request, res: Response) => {
  const html = pageShell(
    'Privacy Policy',
    `
    <h1>FinishX Privacy Policy</h1>
    <p class="meta">Effective Date: December 2026 &middot; App: FinishX (com.finishx.finishx)</p>
    <p>FinishX ("we", "our", or "us") respects your privacy. This Privacy Policy explains what information we collect, how we use it, and your rights regarding your data when using the FinishX mobile application and backend services.</p>

    <h2>1. Information We Collect</h2>
    <ul>
      <li><strong>Account Information:</strong> Name, email address, timezone, and optional profile photo (via email registration or Google Sign-In).</li>
      <li><strong>Commitment &amp; Activity Data:</strong> Your journeys, focus sessions, weekly check-ins, reflections, progress updates, and accountability group messages/tasks that you create inside FinishX.</li>
      <li><strong>Device &amp; Notification Tokens:</strong> Firebase Cloud Messaging (FCM) device tokens used solely to deliver commitment reminders and accountability notifications.</li>
    </ul>

    <h2>2. How We Use Your Information</h2>
    <ul>
      <li>To authenticate your account and sync your journeys across sessions.</li>
      <li>To enable accountability groups, shared progress updates, and course tracking.</li>
      <li>To send reminders and notifications you opt into.</li>
      <li>To maintain reliability, security, and performance of the service.</li>
    </ul>

    <h2>3. Data Sharing &amp; Third-Party Services</h2>
    <p>We do not sell your personal data. We use trusted infrastructure providers to operate FinishX:</p>
    <ul>
      <li><strong>Google Firebase / Google Sign-In:</strong> Authentication and push notification delivery.</li>
      <li><strong>Cloud Hosting &amp; Database Providers:</strong> Secure storage and processing of your account and journey records.</li>
    </ul>
    <p>Information you post inside an accountability group (such as your display name, avatar, tasks, and updates) is visible to other members of that group.</p>

    <h2>4. Data Retention &amp; Account Deletion</h2>
    <p>We retain your data only for as long as your account is active. You can permanently delete your account and all associated personal data at any time directly inside the FinishX app under <strong>Profile &amp; Settings &rarr; Delete Account</strong>, or by visiting our <a href="/delete-account">Account Deletion page</a>.</p>

    <h2>5. Children's Privacy</h2>
    <p>FinishX is not directed to children under 13, and we do not knowingly collect personal information from children under 13.</p>

    <h2>6. Contact Us</h2>
    <p>If you have questions about this Privacy Policy or your data, please contact us at <a href="mailto:support@finishx.app">support@finishx.app</a>.</p>
    `
  );
  res.status(200).type('html').send(html);
});

legalRouter.get('/delete-account', (_req: Request, res: Response) => {
  const html = pageShell(
    'Delete Your FinishX Account',
    `
    <h1>Delete Your FinishX Account</h1>
    <p class="meta">App: FinishX (com.finishx.finishx)</p>
    <p>You can permanently delete your FinishX account and all associated data at any time.</p>

    <div class="card">
      <h2>Option 1: Delete Directly in the App (Instant)</h2>
      <ol>
        <li>Open the <strong>FinishX</strong> app and sign in to your account.</li>
        <li>Go to <strong>Profile &amp; Settings</strong>.</li>
        <li>Scroll to the bottom and tap <strong>Delete Account</strong>.</li>
        <li>Confirm deletion in the prompt.</li>
      </ol>
    </div>

    <div class="card">
      <h2>Option 2: Request Deletion via Email</h2>
      <p>If you no longer have access to the app, send an email from the address associated with your FinishX account to <a href="mailto:support@finishx.app?subject=FinishX%20Account%20Deletion%20Request">support@finishx.app</a> with the subject <strong>"FinishX Account Deletion Request"</strong>. We will verify and permanently delete your account within 7 days.</p>
    </div>

    <h2>What Data Is Deleted</h2>
    <ul>
      <li>Your user profile (name, email, avatar, authentication credentials).</li>
      <li>All active, queued, and archived journeys, focus sessions, and reflections.</li>
      <li>Your accountability group memberships, messages, and push notification tokens.</li>
    </ul>
    <p>Once deleted, this data cannot be recovered. No personal data is retained after account deletion except where required by law.</p>
    `
  );
  res.status(200).type('html').send(html);
});

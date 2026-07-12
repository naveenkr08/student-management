'use strict';

const cds = require('@sap/cds');
const LOG = cds.log('NotificationHelper');

let cachedToken    = null;
let tokenExpiresAt = 0;

function getCredentials() {
  const creds = cds.env.requires?.['alert-notification']?.credentials;

  if (!creds) {
    LOG.warn('[ANS] Credentials not found in .cdsrc-private.json');
    return null;
  }

  const tokenUrl = creds.oauth_url.includes('/oauth/token')
    ? creds.oauth_url
    : `${creds.oauth_url}/oauth/token`;

  return {
    url:          creds.url,
    clientId:     creds.client_id,
    clientSecret: creds.client_secret,
    tokenUrl
  };
}

async function getAccessToken(creds) {
  if (cachedToken && Date.now() < tokenExpiresAt) return cachedToken;

  LOG.info(`[ANS] Fetching token from: ${creds.tokenUrl}`);

  const response = await fetch(creds.tokenUrl, {
    method:  'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body:    new URLSearchParams({
      grant_type:    'client_credentials',
      client_id:     creds.clientId,
      client_secret: creds.clientSecret
    })
    
  });

  if (!response.ok)
    throw new Error(`Token fetch failed: ${await response.text()}`);

  const data     = await response.json();
  cachedToken    = data.access_token;
  tokenExpiresAt = Date.now() + (data.expires_in * 1000) - 30000;

  LOG.info('[ANS] Token fetched successfully.');
  return cachedToken;
}

async function sendEmail({ subject, body, eventTitle, type }) {
  const creds = getCredentials();
  if (!creds) {
    LOG.warn('[ANS] Skipping email — credentials not configured.');
    return;
  }

  const token = await getAccessToken(creds);

  const payload = {
    eventType: `EventMgmt.${type}`,
    resource: {
      resourceName:     eventTitle,
      resourceType:     'CorporateEvent',
      resourceInstance: 'event-conference-mgmt'
    },
    severity: type === 'CANCELLATION' ? 'WARNING' : 'INFO',
    category: 'NOTIFICATION',
    subject,
    body
  };
  
  const response = await fetch(`${creds.url}/cf/producer/v1/resource-events`, {
    method:  'POST',
    headers: {
      'Content-Type':  'application/json',
      'Authorization': `Bearer ${token}`
    },
    body: JSON.stringify(payload)
  });

  if (!response.ok)
    throw new Error(`ANS publish failed: ${await response.text()}`);

  LOG.info(`[ANS] Event published successfully.`);
}

async function sendCancellationEmails(event, registrations, reason) {
  const { NotificationLog } = cds.entities('com.eventmgmt');

  for (const reg of registrations) {
    const logID = cds.utils.uuid();
    await INSERT.into(NotificationLog).entries({
      ID:          logID,
      Event_ID:    event.ID,
      Employee_ID: reg.Employee_ID,
      Channel:     'EMAIL',
      Subject:     `Event Cancelled: ${event.Title}`,
      Body:        `Dear Attendee, the event "${event.Title}" has been cancelled. Reason: ${reason || 'Not specified'}.`,
      Status:      'PENDING',
      createdAt:   new Date().toISOString(),
      modifiedAt:  new Date().toISOString()
    });
    try {
      await sendEmail({
        subject:    `Event Cancelled: ${event.Title}`,
        body:       `Dear Attendee,\n\nThe event "${event.Title}" has been cancelled.\n\nReason: ${reason || 'Not specified'}\n\nWe apologise for any inconvenience.\n\nRegards,\nEvent Management Team`,
        eventTitle: event.Title,
        type:       'CANCELLATION'
      });

      await UPDATE(NotificationLog, logID).set({
        Status: 'SENT',
        SentAt: new Date().toISOString()
      });

      LOG.info(`[ANS] Cancellation notification sent for employee ${reg.Employee_ID}`);

    } catch (err) {
      LOG.error(`[ANS] Failed for employee ${reg.Employee_ID}: ${err.message}`);
      await UPDATE(NotificationLog, logID).set({
        Status:   'FAILED',
        ErrorMsg: err.message.substring(0, 500)
      });
    }
  }
  LOG.info(`[ANS] Processed cancellation notifications for ${registrations.length} registrant(s).`);
}

module.exports = { sendEmail, sendCancellationEmails };
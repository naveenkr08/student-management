'use strict';

const cds = require('@sap/cds');
const { SELECT, UPDATE } = require('@sap/cds/lib/ql/cds-ql');
const LOG = cds.log('RegistrationService');

module.exports = cds.service.impl(async function () {

  const { Registrations, EventFeedback } = this.entities;
  const { Events, Employees }            = cds.entities('com.eventmgmt');

this.before('READ', 'Registrations', async (req) => {
  if (req.user.is('Employee') && !req.user.is('Administrator')) {
   
    const email = req.user.attr?.email || req.user.id;
    console.log('Looking up email:', email);
    
    const employee = await SELECT.one.from(Employees)
      .where({ Email: email });
    
    if (!employee) return req.error(403, 'No employee record found.');
    req.query.where({ Employee_ID: employee.ID });
  }
});
  this.before('CREATE', 'Registrations', async (req) => {
    const { Event_ID, Employee_ID } = req.data;

    const employee = await SELECT.one.from(Employees).where({ ID: Employee_ID });
    if (!employee)
      return req.error(404, `Employee not found.`);
    if (!employee.IsActive)
      return req.error(403, 'Inactive employees cannot register.');

    const event = await SELECT.one.from(Events).where({ ID: Event_ID });
    if (!event)
      return req.error(404, `Event not found.`);
    if (event.Status !== 'PUBLISHED')
      return req.error(409, `Event is not open for registration. Status: ${event.Status}`);

    const existing = await SELECT.one.from(Registrations)
      .where({ Event_ID, Employee_ID, Status: { '!=': 'CANCELLED' } });
    if (existing)
      return req.error(409, `Already registered for this event (status: ${existing.Status}).`);

    const confirmed = await SELECT.one`count(*) as cnt`
      .from(Registrations)
      .where({ Event_ID, Status: 'CONFIRMED' });

    const confirmedCount = parseInt(confirmed.cnt || 0);

    req.data.Status           = confirmedCount < event.MaxCapacity
                                  ? 'CONFIRMED'
                                  : 'WAITLISTED';
    req.data.RegistrationDate = new Date().toISOString();
  });

  this.after('CREATE', 'Registrations', async (data) => {
    const { Event_ID, Status, ID } = data;

    if (Status === 'CONFIRMED') {
      await UPDATE(Events)
        .with('CurrentRegistrations = CurrentRegistrations + 1')
        .where({ ID: Event_ID });
    } else if (Status === 'WAITLISTED') {
      await UPDATE(Events)
        .with('WaitlistCount = WaitlistCount + 1')
        .where({ ID: Event_ID });
    }

    const existingFeedback = await SELECT.one
      .from(EventFeedback)
      .where({ Registration_ID: ID });

    if (!existingFeedback) {
      await INSERT.into(EventFeedback).entries({
        Registration_ID: ID,
        SubmittedAt:     new Date().toISOString()
      });
    }
  });
  this.on('submitFeedback', 'Registrations', async (req) => {
  const param = req.params[0];
  const regId = typeof param === 'object' ? (param.ID ?? param.id) : param;

  const {
    overallRating,
    contentRating,
    speakerRating,
    venueRating,
    organisationRating,
    comments,
    isAnonymous
  } = req.data;

  
  if (req.user.is('Employee') && !req.user.is('Administrator')) {
    const email = req.user.attr?.email || req.user.id;

    const employee = await SELECT.one.from(Employees)
      .where({ Email: email });

    if (!employee) return req.error(403, 'Employee record not found.');

    const ownReg = await SELECT.one.from(Registrations)
      .where({ ID: regId, Employee_ID: employee.ID });

    if (!ownReg) return req.error(403, 'You can only submit feedback for your own registrations.');
  }

  const reg = await SELECT.one.from(Registrations).where({ ID: regId });
  if (!reg)
    return req.error(404, 'Registration not found.');

  if (reg.Status === 'CANCELLED')
    return req.error(409, 'Cannot submit feedback for a cancelled registration.');

  const ratings = { overallRating, contentRating, speakerRating, venueRating, organisationRating };
  for (const [field, value] of Object.entries(ratings)) {
    if (value !== null && value !== undefined && (value < 1 || value > 5)) {
      return req.error(422, `${field} must be between 1 and 5.`);
    }
  }

  const existing = await SELECT.one
    .from(EventFeedback)
    .where({ Registration_ID: regId });

  if (existing) {
    await UPDATE(EventFeedback)
      .set({
        OverallRating      : overallRating,
        ContentRating      : contentRating,
        SpeakerRating      : speakerRating,
        VenueRating        : venueRating,
        OrganisationRating : organisationRating,
        Comments           : comments,
        isAnonymous        : isAnonymous ?? false,
        SubmittedAt        : new Date().toISOString()
      })
      .where({ Registration_ID: regId });
   
  } else {
    await INSERT.into(EventFeedback).entries({
      ID                 : cds.utils.uuid(),
      Registration_ID    : regId,
      OverallRating      : overallRating,
      ContentRating      : contentRating,
      SpeakerRating      : speakerRating,
      VenueRating        : venueRating,
      OrganisationRating : organisationRating,
      Comments           : comments,
      isAnonymous        : isAnonymous ?? false,
      SubmittedAt        : new Date().toISOString()
    });
  
  }

  LOG.info(`Feedback submitted for registration ${regId}`);
  return 'Feedback submitted successfully!';
});

 this.on('cancelRegistration', 'Registrations', async (req) => {

  const regId =
    req.data.ID ||
    req.params?.[0]?.ID ||
    req.params?.[0];

  if (!regId)
    return req.error(400, 'Registration ID is missing.');

  const { Registrations: svcRegs, EventCatalog: svcEvents } = this.entities;

  const reg = await SELECT.one
    .from(svcRegs)
    .where({ ID: regId });

  if (!reg)
    return req.error(404, `Registration ${regId} not found.`);

  if (reg.Status === 'CANCELLED')
    return req.error(409, 'Registration is already cancelled.');

  const wasConfirmed  = reg.Status === 'CONFIRMED';
  const wasWaitlisted = reg.Status === 'WAITLISTED';

  await UPDATE(svcRegs)
    .set({ Status: 'CANCELLED' })
    .where({ ID: regId });

  if (wasConfirmed) {

    await UPDATE(svcEvents)
      .set({
        CurrentRegistrations: { '-=': 1 }
      })
      .where({ ID: reg.Event_ID });

  } else if (wasWaitlisted) {

    await UPDATE(svcEvents)
      .set({
        WaitlistCount: { '-=': 1 }
      })
      .where({ ID: reg.Event_ID });

  }
 

  LOG.info(`Registration ${regId} cancelled.`);

  return 'Registration cancelled successfully.';
});

  this.on('register', async (req) => {
    const { eventID, employeeID } = req.data;

    const employee = await SELECT.one.from(Employees).where({ ID: employeeID });
    if (!employee)
      return req.error(404, `Employee not found.`);
    if (!employee.IsActive)
      return req.error(403, 'Inactive employees cannot register.');

    const event = await SELECT.one.from(Events).where({ ID: eventID });
    if (!event)
      return req.error(404, `Event not found.`);
    if (event.Status !== 'PUBLISHED')
      return req.error(409, `Event is not open for registration. Status: ${event.Status}`);

    const existing = await SELECT.one.from(Registrations)
      .where({ Event_ID: eventID, Employee_ID: employeeID, Status: { '!=': 'CANCELLED' } });
    if (existing)
      return req.error(409, `Already registered for this event (status: ${existing.Status}).`);

    const confirmed = await SELECT.one`count(*) as cnt`
      .from(Registrations)
      .where({ Event_ID: eventID, Status: 'CONFIRMED' });

    const confirmedCount = parseInt(confirmed.cnt || 0);

    let status, message, position = null;

    if (confirmedCount < event.MaxCapacity) {
      status  = 'CONFIRMED';
      message = 'Successfully registered. See you there!';
    } else {
      const waitlisted = await SELECT.one`count(*) as cnt`
        .from(Registrations)
        .where({ Event_ID: eventID, Status: 'WAITLISTED' });
      position = parseInt(waitlisted.cnt || 0) + 1;
      status   = 'WAITLISTED';
      message  = `Event is full. You are on the waitlist at position ${position}.`;
    }
    const newReg = {
      ID:               cds.utils.uuid(),
      Event_ID:         eventID,
      Employee_ID:      employeeID,
      RegistrationDate: new Date().toISOString(),
      Status:           status,
      createdAt:        new Date().toISOString(),
      modifiedAt:       new Date().toISOString()
    };
  
    await INSERT.into(Registrations).entries(newReg);

    if (status === 'CONFIRMED') {
      await UPDATE(Events)
        .with('CurrentRegistrations = CurrentRegistrations + 1')
        .where({ ID: eventID });
    } else {
      await UPDATE(Events)
        .with('WaitlistCount = WaitlistCount + 1')
        .where({ ID: eventID });
    }

    LOG.info(`Employee ${employeeID} registered for event ${eventID} — ${status}`);
    return { registrationID: newReg.ID, status, message, position };
  });

 this.on('Register','Registrations',async(req)=>{
     const param = req.params[0];
    const regId = typeof param === 'object'
      ? (param.ID ?? param.id)
      : param;
    if(!regId){
      return req.error(400,'Registration ID is missing.');
    }
    const reg=await SELECT.one.from(Registrations).where({ ID:regId });
    if(reg.Status === 'CANCELLED'){
      await UPDATE(Registrations).set({ Status:'CONFIRMED'}).where({ ID:regId })
      return SELECT.one.from(Registrations).where({ ID:regId });
    }else{
      return req.error(409,'Registration is in Confirmed status already');
    }
 
 })
  
  this.on('promoteFromWaitlist', async (req) => {
    const { eventID } = req.data;

    const event = await SELECT.one.from(Events).where({ ID: eventID });
    if (!event)
      return req.error(404, `Event not found.`);
    if (event.Status === 'CANCELLED')
      return req.error(409, 'Event is cancelled. No promotion possible.');

    const next = await SELECT.one.from(Registrations)
      .where({ Event_ID: eventID, Status: 'WAITLISTED' })
      .orderBy({ RegistrationDate: 'asc' });

    if (!next)
      return 'No waitlisted registrations to promote.';

    await UPDATE(Registrations).set({ Status: 'CONFIRMED' }).where({ ID: next.ID });
    await UPDATE(Events)
      .with('CurrentRegistrations = CurrentRegistrations + 1, WaitlistCount = WaitlistCount - 1')
      .where({ ID: eventID });

    LOG.info(`Promoted registration ${next.ID} from WAITLISTED to CONFIRMED.`);
    return `Registration ${next.ID} promoted from WAITLISTED to CONFIRMED.`;
  });

});
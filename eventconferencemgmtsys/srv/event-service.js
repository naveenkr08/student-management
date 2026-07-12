'use strict';

const cds = require('@sap/cds');
const { sendCancellationEmails } = require('./notification-helper');
const LOG = cds.log('EventService');


module.exports = cds.service.impl(async function () {

  const {
    Events,
    Sessions,
    Registrations,
    RegistrationView,
    Employees,
    EventFeedback,
    NotificationLog
  } = cds.entities('com.eventmgmt');

 
  this.before('READ', 'Events', async (req) => {
    const now = new Date().toISOString();
    await UPDATE(Events)
      .set({ Status: 'ONGOING' })
      .where({
        Status       : 'PUBLISHED',
        StartDateTime: { '<=': now },
        EndDateTime  : { '>': now }
      });
    await UPDATE(Events)
      .set({ Status: 'COMPLETED' })
      .where({
        Status     : { in: ['ONGOING', 'PUBLISHED'] },
        EndDateTime: { '<=': now }
      });
  });
  
 this.after('READ', 'Events', async (events) => {

  const setCriticality = (event) => {

    switch (event.Status) {

      case 'PUBLISHED':
      case 'ONGOING':
      case 'COMPLETED':
        event.StatusCriticality = 3;
        break;

      case 'DRAFT':
        event.StatusCriticality = 2;
        break;

      case 'CANCELLED':
        event.StatusCriticality = 1; 
        break;

      default:
        event.StatusCriticality = 0; 
    }
  };

  if (Array.isArray(events)) {
    events.forEach(setCriticality);
  } else if (events) {
    setCriticality(events);
  }

});
  this.on('publishEvent', 'Events', async (req) => {
    const eventId = req.params[0]?.ID ?? req.params[0];

    const event = await SELECT.one.from(Events).where({ ID: eventId });
    if (!event)
      return req.error(404, `Event ${eventId} not found.`);
    if (!['DRAFT', 'COMPLETED', 'ONGOING'].includes(event.Status))
      return req.error(409, `Cannot publish. Current status: ${event.Status}`);
    if (!event.StartDateTime || !event.EndDateTime)
      return req.error(422, 'Start and end date/times are required before publishing.');

    const sessionCount = await SELECT.one`count(*) as cnt`
      .from(Sessions)
      .where({ Event_ID: eventId });

    if (parseInt(sessionCount.cnt) === 0)
      return req.error(422, 'At least one session is required before publishing.');

    const { Events: svcEvents } = this.entities;
    await UPDATE(svcEvents)
      .set({ Status: 'PUBLISHED' })
      .where({ ID: eventId });
  
    return await SELECT.one.from(Events).where({ ID: eventId });
  });

  this.on('cancelEvent', 'Events', async (req) => {
    const eventId    = req.params[0]?.ID ?? req.params[0];
    const { reason } = req.data;

    const event = await SELECT.one.from(Events).where({ ID: eventId });

    if (!event)
      return req.error(404, `Event ${eventId} not found.`);

    if (event.Status === 'CANCELLED')
      return req.error(409, 'Event is already cancelled.');

    
    const activeRegs = await SELECT.from(Registrations)
      .where({ Event_ID: eventId, Status: { '!=': 'CANCELLED' } });

    await UPDATE(Registrations)
      .set({ Status: 'CANCELLED' })
      .where({ Event_ID: eventId, Status: { '!=': 'CANCELLED' } });

    const { Events: svcEvents } = this.entities;
    await UPDATE(svcEvents)
      .set({ Status: 'CANCELLED' })
      .where({ ID: eventId });

     

    LOG.warn(`Event ${eventId} cancelled. ${activeRegs.length} registrations cancelled.`);

   
    const employeeIds = activeRegs.map(r => r.Employee_ID);
    const employees   = employeeIds.length > 0
      ? await SELECT.from(Employees).where({ ID: { in: employeeIds } })
      : [];

    const emailMap = {};
    for (const emp of employees) {
      emailMap[emp.ID] = emp.Email;
    }

    const registrationsWithEmail = activeRegs
      .filter(reg => emailMap[reg.Employee_ID])
      .map(reg => ({
        Employee_ID  : reg.Employee_ID,
        employeeEmail: emailMap[reg.Employee_ID]
      }));

    event.ID = eventId;
    await sendCancellationEmails(event, registrationsWithEmail, reason);

    return await SELECT.one.from(Events).where({ ID: eventId });
  });

  
  this.on('closeRegistration', 'Events', async (req) => {
    const eventId = req.params[0]?.ID ?? req.params[0];

    const event = await SELECT.one.from(Events).where({ ID: eventId });

    if (!event)
      return req.error(404, `Event ${eventId} not found.`);

    if (event.Status !== 'PUBLISHED')
      return req.error(409, `Only PUBLISHED events can be closed. Current: ${event.Status}`);

    const { Events: svcEvents } = this.entities;
    await UPDATE(svcEvents)
      .set({ Status: 'COMPLETED' })
      .where({ ID: eventId });

    return await SELECT.one.from(Events).where({ ID: eventId });
  });

  this.on('verifyRegistration', 'Events', async (req) => {
    const eventId = req.params[0]?.ID ?? req.params[0];

    const event = await SELECT.one.from(Events).where({ ID: eventId });

    if (!event)
      return req.error(404, `Event ${eventId} not found.`);

    
    const cancelledRegs = await SELECT.from(Registrations)
      .where({ Event_ID: eventId, Status: 'CANCELLED' });

    for (const reg of cancelledRegs) {
      await DELETE.from(Registrations).where({ ID: reg.ID });

      await UPDATE(Events)
        .set('CurrentRegistrations = CurrentRegistrations - 1')
        .where({ ID: eventId });
    }

    LOG.info(`Verified registrations for event ${eventId}. Removed ${cancelledRegs.length} cancelled registrations.`);

    return await SELECT.one.from(Events).where({ ID: eventId });
  });

  
  this.on('promoteFromWaitlist', 'Events', async (req) => {
    const eventId = req.params[0]?.ID ?? req.params[0];

    const event = await SELECT.one.from(Events).where({ ID: eventId });

    if (!event)
      return req.error(404, `Event ${eventId} not found.`);

    if (event.Status === 'CANCELLED')
      return req.error(409, 'Cannot promote from a cancelled event.');

    
    const next = await SELECT.one.from(Registrations)
      .where({ Event_ID: eventId, Status: 'WAITLISTED' })
      .orderBy({ RegistrationDate: 'asc' });

    if (!next)
      return req.error(404, `No waitlisted registrations for "${event.Title}".`);

    await UPDATE(Registrations)
      .set({ Status: 'CONFIRMED' })
      .where({ ID: next.ID });

    await UPDATE(Events)
      .set({
        CurrentRegistrations: { '+=': 1 },
        WaitlistCount       : { '-=': 1 }
      })
      .where({ ID: eventId });

    LOG.info(`Promoted registration ${next.ID} from WAITLISTED to CONFIRMED.`);

    return await SELECT.one.from(Events).where({ ID: eventId });
  });
  this.on('registerNewEmployee', 'Events', async (req) => {
  const {
    firstName, lastName, email,
    department, jobTitle, employeeCode,
    dietaryNotes, specialNeeds
  } = req.data;

  const eventId = req.params[0]?.ID ?? req.params[0];

  const event = await SELECT.one.from(Events).where({ ID: eventId });
  if (!event)
    return req.error(404, 'Event not found.');
  if (event.Status !== 'PUBLISHED')
    return req.error(400, `Registration is not open. Event status: ${event.Status}`);

  if (!firstName || !lastName || !email)
    return req.error(422, 'First name, last name, and email are required.');

  const existingEmp = await SELECT.one.from(Employees).where({ Email: email });
  if (existingEmp) {
    return req.error(409, `An employee with email "${email}" already exists. Use "Register Employee" instead.`);
  }

  const newEmployeeId = cds.utils.uuid();
  await INSERT.into(Employees).entries({
    ID          : newEmployeeId,
    EmployeeCode: employeeCode || `EMP-${Date.now()}`,
    FirstName   : firstName,
    LastName    : lastName,
    Email       : email,
    Department  : department,
    JobTitle    : jobTitle,
    IsActive    : true
  });

  LOG.info(`New employee created: ${newEmployeeId} (${email})`);

  const countResult = await SELECT.one`count(*) as cnt`
    .from(Registrations)
    .where({ Event_ID: eventId, Status: 'CONFIRMED' });

  const actualConfirmed = parseInt(countResult.cnt || 0);
  const isFull  = actualConfirmed >= event.MaxCapacity;
  const status  = isFull ? 'WAITLISTED' : 'CONFIRMED';


  const newReg = {
    ID              : cds.utils.uuid(),
    Event_ID        : eventId,
    Employee_ID     : newEmployeeId,
    RegistrationDate: new Date().toISOString(),
    Status          : status,
    DietaryNotes    : dietaryNotes,
    SpecialNeeds    : specialNeeds
  };

  await INSERT.into(Registrations).entries(newReg);

  if (isFull) {
    await UPDATE(Events)
      .set({ WaitlistCount: { '+=': 1 } })
      .where({ ID: eventId });
    req.info('Event is full. New employee added to waitlist.');
  } else {
    await UPDATE(Events)
      .set({ CurrentRegistrations: { '+=': 1 } })
      .where({ ID: eventId });
    req.info('New employee created and registration confirmed.');

   
  }

  return await SELECT.one.from(RegistrationView).where({ ID: newReg.ID });
});

  this.on('registerEmployee', 'Events', async (req) => {
  const { employeeId, dietaryNotes, specialNeeds } = req.data;
  const eventId = req.params[0]?.ID ?? req.params[0];

  const event = await SELECT.one.from(Events).where({ ID: eventId });
  if (!event) return req.error(404, 'Event not found.');

  if (event.Status !== 'PUBLISHED')
    return req.error(400, `Registration is not open. Event status: ${event.Status}`);

  const countResult = await SELECT.one`count(*) as cnt`
    .from(Registrations)
    .where({ Event_ID: eventId, Status: 'CONFIRMED' });

  const actualConfirmed = parseInt(countResult.cnt || 0);
  const existing = await SELECT.one.from(Registrations)
    .where({ Event_ID: eventId, Employee_ID: employeeId });

  if (existing && existing.Status !== 'CANCELLED')
    return req.error(409, `Employee already registered with status: ${existing.Status}`);

  
  const isFull = actualConfirmed >= event.MaxCapacity;
  const status = isFull ? 'WAITLISTED' : 'CONFIRMED';

  const newReg = {
    ID              : cds.utils.uuid(),
    Event_ID        : eventId,
    Employee_ID     : employeeId,
    RegistrationDate: new Date().toISOString(),
    Status          : status,
    DietaryNotes    : dietaryNotes,
    SpecialNeeds    : specialNeeds
  };

  await INSERT.into(Registrations).entries(newReg);


  if (isFull) {
    await UPDATE(Events)
      .set({ WaitlistCount: { '+=': 1 } })
      .where({ ID: eventId });
    req.info('Event is full. Employee added to waitlist.');
  } else {
    await UPDATE(Events)
      .set({ CurrentRegistrations: { '+=': 1 } })
      .where({ ID: eventId });
    req.info('Registration confirmed successfully.');
  }


  return await SELECT.one.from(RegistrationView).where({ ID: newReg.ID });
});
 
  this.on('getCapacityStatus', async (req) => {
    const { eventID } = req.data;

    const event = await SELECT.one.from(Events).where({ ID: eventID });

    if (!event)
      return req.error(404, `Event ${eventID} not found.`);

    const confirmed  = await SELECT.one`count(*) as cnt`
      .from(Registrations)
      .where({ Event_ID: eventID, Status: 'CONFIRMED' });

    const waitlisted = await SELECT.one`count(*) as cnt`
      .from(Registrations)
      .where({ Event_ID: eventID, Status: 'WAITLISTED' });

    const registeredCount = parseInt(confirmed.cnt  || 0);
    const waitlistedCount = parseInt(waitlisted.cnt || 0);
    const available       = Math.max(0, event.MaxCapacity - registeredCount);

    return {
      eventID,
      title     : event.Title,
      total     : event.MaxCapacity,
      registered: registeredCount,
      waitlisted: waitlistedCount,
      available,
      isFull    : available === 0
    };
  });

  this.on('getFeedbackSummary', async (req) => {
    const { eventID } = req.data;

    const regs = await SELECT.from(Registrations)
      .columns('ID')
      .where({ Event_ID: eventID });

    if (!regs || regs.length === 0)
      return {
        eventID,
        responseCount  : 0,
        avgOverall     : null,
        avgContent     : null,
        avgSpeaker     : null,
        avgVenue       : null,
        avgOrganisation: null
      };

    const regIDs = regs.map(r => r.ID);

    const rows = await SELECT.from(EventFeedback)
      .where({ Registration_ID: { in: regIDs } });

    if (!rows || rows.length === 0)
      return {
        eventID,
        responseCount  : 0,
        avgOverall     : null,
        avgContent     : null,
        avgSpeaker     : null,
        avgVenue       : null,
        avgOrganisation: null
      };

    const avg = field => parseFloat(
      (rows.reduce((s, r) => s + (r[field] || 0), 0) / rows.length).toFixed(2)
    );

    return {
      eventID,
      responseCount  : rows.length,
      avgOverall     : avg('OverallRating'),
      avgContent     : avg('ContentRating'),
      avgSpeaker     : avg('SpeakerRating'),
      avgVenue       : avg('VenueRating'),
      avgOrganisation: avg('OrganisationRating')
    };
  });

});
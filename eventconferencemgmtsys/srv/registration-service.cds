using { com.eventmgmt as db } from '../db/schema';

service RegistrationService @(path:'/registration') {

 @cds.redirection.target
 @odata.draft.enabled

  @(restrict: [
    {
      grant: ['READ', 'submitFeedback'],
      to: 'Employee',
     
    },
    {
      grant: ['READ','WRITE','CREATE','UPDATE'],
      to: 'EventOrganizer'
    },
    {
      grant: '*',
      to: 'Administrator'
    }
  ])

  entity Registrations as projection on db.Registrations {
  *,
  Event : redirected to EventCatalog,   
  Employee,
  sessionPreferences,
  feedback
}
actions {
  @(
    Core.OperationAvailable: {
      $edmJson: { $Ne: [{ $Path: 'Status' }, 'CANCELLED'] }
    }
  )
  action cancelRegistration() returns String;
  action Register() returns Registrations;
   action submitFeedback(
    overallRating      : Integer,
    contentRating      : Integer,
    speakerRating      : Integer,
    venueRating        : Integer,
    organisationRating : Integer,
    comments           : String,
    isAnonymous        : Boolean
  ) returns String
  
};

  
  @(restrict: [
    {
      grant: ['READ', 'CREATE', 'UPDATE'],
      to: 'Employee'
    },
    {
      grant: ['READ'],
      to: 'EventOrganizer'
    },
    {
      grant: '*',
      to: 'Administrator'
    }
  ])

  entity EventFeedback as projection on db.EventFeedback;

  @readonly

  @(restrict: [
    { grant: ['READ'], to: 'Employee' },
    { grant: ['READ'], to: 'EventOrganizer' },
    { grant: ['READ'], to: 'Administrator' }
  ])

//  entity EventCatalog as projection on db.Events {
//     *,
//     Venue.Name as VenueName,

//     (MaxCapacity - CurrentRegistrations) as AvailableSlots : Integer,

//     case
//       when CurrentRegistrations >= MaxCapacity         then 'FULL'
//       when CurrentRegistrations >= (MaxCapacity * 0.8) then 'NEAR FULL'
//       else 'AVAILABLE'
//     end as CapacityIndicator : String,
//     case
//       when CurrentRegistrations >= MaxCapacity         then 1
//       when CurrentRegistrations >= (MaxCapacity * 0.8) then 2
//       else 3
//     end as CapacityStatus : Integer
//   };

entity EventCatalog as projection on db.Events {
  *,
  Venue.Name as VenueName,

  (MaxCapacity - CurrentRegistrations) as AvailableSlots : Integer,

  case
    when CurrentRegistrations >= MaxCapacity         then 'FULL'
    when CurrentRegistrations >= (MaxCapacity * 0.8) then 'NEAR FULL'
    else 'AVAILABLE'
  end as CapacityIndicator : String,

  case
    when CurrentRegistrations >= MaxCapacity         then 1
    when CurrentRegistrations >= (MaxCapacity * 0.8) then 2
    else 3
  end as CapacityStatus : Integer
};
  @readonly
  entity Employees as projection on db.Employees;
  
  @(restrict: [
    { grant: '*', to: 'Employee' }
  ])
  action register(
    eventID    : UUID,
    employeeID : UUID
  ) returns RegistrationResult;


  @(restrict: [
    { grant: '*', to: 'EventOrganizer' },
    { grant: '*', to: 'Administrator' }
  ])

  action promoteFromWaitlist(
    eventID : UUID
  ) returns String;

  type RegistrationResult {

    registrationID : UUID;

    status         : String;

    message        : String;

    position       : Integer;
  }

}
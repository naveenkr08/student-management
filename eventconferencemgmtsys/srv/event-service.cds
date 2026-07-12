using { com.eventmgmt as db } from '../db/schema';



service EventService @(path: '/event') {
  
  @(
    Aggregation.ApplySupported: {
      Transformations: [
        'aggregate',
        'groupby',
        'filter',
        'orderby',
        'top',
        'skip',
        'search'
      ],
      Rollup: #None,
      PropertyRestrictions: true,
      GroupableProperties: [
        Status,
        EventType,
        Title,
        StartDateTime
      ],
      AggregatableProperties: [
        { Property: MaxCapacity },
        { Property: CurrentRegistrations },
        { Property: WaitlistCount }
      ]
    }
  )
  @Analytics.AggregatedProperty #totalCapacity: {
    Name                 : 'TotalCapacity',
    AggregationMethod    : 'sum',
    AggregatableProperty : 'MaxCapacity',
    ![@Common.Label]     : 'Total Capacity'
  }

  @Analytics.AggregatedProperty #registeredCount: {
    Name                 : 'RegisteredCount',
    AggregationMethod    : 'sum',
    AggregatableProperty : 'CurrentRegistrations',
    ![@Common.Label]     : 'Registered Count'
  }

  @Analytics.AggregatedProperty #waitlistedCount: {
    Name                 : 'WaitlistedCount',
    AggregationMethod    : 'sum',
    AggregatableProperty : 'WaitlistCount',
    ![@Common.Label]     : 'Waitlisted Count'
  }

  @(restrict: [
    { grant: ['READ'],                            to: 'Employee'},
    { grant: ['READ','CREATE','UPDATE','DELETE'], to: 'EventOrganizer'},
    { grant: '*',                                 to: 'Administrator' },
    { grant:'registerNewEmployee',                to:'Employee' },
    { grant:'registerEmployee',                   to:'Employee' },
    { grant:'getFormattedAddress',                to:'Employee' },
    { grant:'publishEvent',                       to:'EventOrganizer' },
    { grant:'cancelEvent',                        to:'EventOrganizer'}
 
  ])

  @odata.draft.enabled
  entity Events as projection on db.Events {

    *,
    
    @Aggregation.default: #SUM
    MaxCapacity,

    @Aggregation.default: #SUM
    CurrentRegistrations,

    @Aggregation.default: #SUM
    WaitlistCount,
  
   registrations:redirected to RegistrationsView,
   Venue,
   Organizer
   
  }

  actions {

    action publishEvent()
      returns Events;

    action cancelEvent(
      reason : String
    ) returns Events;

    action closeRegistration()
      returns Events;

    action verifyRegistration() returns Events;  

 
   action registerNewEmployee(
    firstName    : String,
    lastName     : String,
    email        : String,
    department   : String,
    jobTitle     : String,
    employeeCode : String,
    dietaryNotes : String,
    specialNeeds : String
  ) returns RegistrationsView;
 
 
 action registerEmployee(
    employeeId   : UUID,
    dietaryNotes : String,
    specialNeeds : String
  ) returns RegistrationsView;
};
 
  @(restrict: [
    { grant: ['READ'], to: 'Employee'       },
    { grant: '*',      to: 'EventOrganizer' },
    { grant: '*',      to: 'Administrator'  }
  ])

  entity Venues as projection on db.Venues;
 
 type FormattedAddress  {
  lat     : Decimal(10,6);
  lon     : Decimal(10,6);
  display : String;
}

  @(restrict: [
  { grant: ['READ'], to: 'Employee'       },
  { grant: ['READ'], to: 'EventOrganizer' },
  { grant: '*',      to: 'Administrator'  }
])
entity Employees as projection on db.Employees;


  @(restrict: [
    { grant: ['READ'], to: 'Employee'       },
    { grant: '*',      to: 'EventOrganizer' },
    { grant: '*',      to: 'Administrator'  }
  ])
 
  entity Sessions as projection on db.Sessions;

 @readonly
 entity RegistrationsView as projection on db.RegistrationView{
   *,
 }
 actions{
  action register() returns RegistrationsView;
 }
 
  @(restrict: [
    { grant: '*', to: 'Employee'       },
    { grant: '*', to: 'EventOrganizer' },
    { grant: '*', to: 'Administrator'  }
  ])

  function getCapacityStatus(
    eventID : UUID
  ) returns CapacityStatus;

  @(restrict: [
    { grant: '*', to: 'EventOrganizer' },
    { grant: '*', to: 'Administrator'  }
  ])

  function getFeedbackSummary(
    eventID : UUID
  ) returns FeedbackSummary;



  type CapacityStatus {

    eventID    : UUID;
    title      : String;
    total      : Integer;
    registered : Integer;
    waitlisted : Integer;
    available  : Integer;
    isFull     : Boolean;

  }

  type FeedbackSummary {

    eventID         : UUID;
    responseCount   : Integer;
    avgOverall      : Decimal(3,2);
    avgContent      : Decimal(3,2);
    avgSpeaker      : Decimal(3,2);
    avgVenue        : Decimal(3,2);
    avgOrganisation : Decimal(3,2);

  }

}
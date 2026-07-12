namespace com.eventmgmt;

using { cuid, managed, sap.common.CodeList} from '@sap/cds/common';

type EventType:String(30) enum{
    Conference= 'CONFERENCE';
    Workshop='WORKSHOP';
    Training='TRAINING';
    Seminar='SEMINAR';
    Townhall='TOWNHALL';
    Networking='NETWORKING';
}
type EventStatus:String(20) enum{
    Draft='DRAFT';
    Published='PUBLISHED';
    Ongoing='ONGOING';
    Completed='COMPLETED';
    Cancelled='CANCELLED';
}
type RegistrationStatus:String(20) enum{
    Confirmed='CONFIRMED';
    Waitlisted='WAITLISTED';
    Cancelled='CANCELLED';
    Attended='ATTENDED';

}
type CapacityIndicator : String(20) enum {
    Available = 'AVAILABLE';
    NearFull  = 'NEAR FULL';
    Full      = 'FULL';
}


entity Employees:cuid{
    EmployeeCode:String(20);
    FirstName:String(100);
    LastName:String(100);
    Email:String(255) ;
    Department:String(100);
    JobTitle:String(100);
    IsActive:Boolean default true;
    registrations : Association to many Registrations on registrations.Employee = $self;
}

entity Venues:cuid{
    VenueCode:String(20) ;
    Name:String(200) ;
    Location:String(500) ;
    City:String(100);
    Country:String(100);
    Capacity:Integer;
    Facilities:String(500);
    isActive:Boolean default true;
    events : Association to many Events on events.Venue = $self;
}

entity Events:cuid,managed{
    EventCode:String(30) ;
    Title:String(200) ;
    Description:String(2000);
    EventType:EventType ;
    StartDateTime:DateTime ;
    EndDateTime:DateTime ;
    MaxCapacity:Integer;
    CurrentRegistrations:Integer default 0;
    WaitlistCount:Integer default 0;
    Status:EventStatus default 'DRAFT';
   StatusCriticality : Integer @cds.persistence.skip;
    Tags:String(500);
    BannerImageUrl:String(500);
    Venue:Association to Venues;
    Organizer:Association to Employees;
    sessions:Composition of many Sessions on sessions.Event=$self;
    registrations:Composition of many Registrations on registrations.Event=$self;
    catering:Composition of many EventCatering on catering.Event=$self;

}

entity Sessions:cuid{
    Event:Association to Events ;
    Title:String(200);
    Description:String(1000);
    Speaker:String(200);
    SpeakerBio:String(500);
    StartTime:DateTime ;
    EndTime:DateTime;
    RoomNo:String(100);
    MaxAttendees:Integer;
    Track:String(100);
    preferences  : Association to many SessionPreferences on preferences.Session = $self;
}
entity Registrations:cuid,managed{
    Event:Association to Events;
    Employee:Association to Employees;
    RegistrationDate:DateTime;
    Status:RegistrationStatus; 
    DietaryNotes:String(500);
    SpecialNeeds:String(500);
    sessionPreferences : Composition of many SessionPreferences on sessionPreferences.Registration = $self;
    feedback : Composition of one EventFeedback
           on feedback.Registration = $self;
}

entity SessionPreferences:cuid{
    Registration:Association to Registrations not null;
    Session:Association to Sessions not null;
    Priority:Integer default 1;
}

entity EventFeedback:cuid,managed{
    Registration:Association to Registrations;
    OverallRating:Integer;
    ContentRating:Integer ;
    SpeakerRating:Integer;
    VenueRating:Integer;
    OrganisationRating:Integer;
    Comments:String(2000);
    isAnonymous:Boolean default false;
    SubmittedAt:DateTime;
    
}

entity EventCatering : cuid {
  Event        : Association to Events ;
  MealType     : String(50);   
  Description  : String(500);
  Vendor       : String(200);
  HeadCount    : Integer;
  SpecialMenus : String(500);  
  ScheduledAt  : DateTime;
}

entity NotificationLog : cuid, managed {
  Event      : Association to Events    not null;
  Employee   : Association to Employees;
  Channel    : String(20) not null;    
  Subject    : String(300) not null;
  Body       : String(2000);
  SentAt     : DateTime;
  Status     : String(20) default 'PENDING';   
  ErrorMsg   : String(500);
}

entity RegistrationView as select from Registrations{
   ID,
   Event,
   Employee,
   RegistrationDate,
   Status,
   DietaryNotes,
   SpecialNeeds,
   Employee.FirstName as EmployeeFirstName:String(100),
   Employee.LastName as EmployeeLastName:String(100),
   Employee.Department as EmployeeDepartment:String(100),
   Employee.Email as EmployeeEmail:String(255)


}

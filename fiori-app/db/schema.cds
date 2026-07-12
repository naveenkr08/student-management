namespace eventmanagement;

entity Events {
    key ID            : UUID;
    eventName         : String(100);
    description       : String(500);
    category          : String(50);
    startDate         : Date;
    endDate           : Date;
    location          : String(100);
    capacity          : Integer;
    availableSeats    : Integer;
    status            : String(20);

    organizer         : Association to Organizers;
    venue             : Association to Venues;

    registrations     : Composition of many Registrations
                        on registrations.event = $self;
}
entity Registrations {
    key ID            : UUID;

    participantName   : String(100);
    email             : String(100);
    mobile            : String(20);

    registrationDate  : Date;
    paymentStatus     : String(20);
    attendanceStatus  : String(20);

    event             : Association to Events;
}
entity Organizers {
    key ID            : UUID;

    organizerName     : String(100);
    email             : String(100);
    mobile            : String(20);

    organization      : String(100);

    events            : Association to many Events
                         on events.organizer = $self;
}

entity Venues {
    key ID            : UUID;

    venueName         : String(100);
    city              : String(50);
    state             : String(50);
    address           : String(200);

    capacity          : Integer;

    events            : Association to many Events
                         on events.venue = $self;
}
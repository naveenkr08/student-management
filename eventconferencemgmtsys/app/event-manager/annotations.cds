using EventService from '../../srv/event-service';



annotate EventService.RegistrationsView with {

  Status @(
    UI.ValueCriticality : [
      { Value: 'CONFIRMED',  Criticality: #Positive },
      { Value: 'ATTENDED',   Criticality: #Positive },

      { Value: 'WAITLISTED', Criticality: #Critical },

      { Value: 'CANCELLED',  Criticality: #Negative }
    ],

    UI.CriticalityRepresentation : #WithIcon
  );

};


annotate EventService.Events with @(

  UI.HeaderInfo: {
    TypeName       : 'Event',
    TypeNamePlural : 'Events',
    Title          : { Value: Title },
    Description    : { Value: EventType }
  },

  UI.SelectionFields: [
    Status,
    EventType,
    Venue_ID,
    StartDateTime,
  ],

  UI.SelectionPresentationVariant #Default: {
    $Type : 'UI.SelectionPresentationVariantType',

    PresentationVariant: {
      $Type : 'UI.PresentationVariantType',

      Visualizations: [
        '@UI.Chart#CapacityChart',
        '@UI.LineItem'
      ]
    }
  },

  UI.Chart #CapacityChart: {

    $Type     : 'UI.ChartDefinitionType',
    Title     : 'Event Capacity Overview',
    ChartType : #Column,

    Dimensions: [
      EventType
    ],

    DimensionAttributes: [
      {
        $Type     : 'UI.ChartDimensionAttributeType',
        Dimension : EventType,
        Role      : #Category
      }
    ],

    DynamicMeasures: [
      '@Analytics.AggregatedProperty#totalCapacity',
      '@Analytics.AggregatedProperty#registeredCount',
      '@Analytics.AggregatedProperty#waitlistedCount'
    ]
  },

  UI.LineItem: [

    { Value: EventCode,            Label: 'Code' },
    { Value: Title,                Label: 'Title' },
    { Value: EventType,            Label: 'Type' },
    { Value: StartDateTime,        Label: 'Start' },
    { Value: MaxCapacity,          Label: 'Capacity' },
    { Value: CurrentRegistrations, Label: 'Registered' },
    { Value: WaitlistCount,        Label: 'Waitlisted' },

   {
  $Type       : 'UI.DataField',
  Value       : Status,
  Label       : 'Status',
  Criticality : StatusCriticality
},

    {
      $Type  : 'UI.DataFieldForAction',
      Action : 'EventService.publishEvent',
      Label  : 'Publish',
      Inline : true
    },

    {
      $Type  : 'UI.DataFieldForAction',
      Action : 'EventService.cancelEvent',
      Label  : 'Cancel Event',
      Inline : true
    },

    {
      $Type  : 'UI.DataFieldForAction',
      Action : 'EventService.closeRegistration',
      Label  : 'Close Registration',
      Inline : true
    },

  ],

  UI.FieldGroup #GeneralInfo: {

    Label: 'General Information',

    Data: [

      { Value: EventCode,   Label: 'Event Code' },
      { Value: Title,       Label: 'Title' },
      { Value: Description, Label: 'Description' },
      { Value: EventType,   Label: 'Event Type' },
      { Value: Tags,        Label: 'Tags' },
      { Value: MaxCapacity, Label: 'Max Capacity' },

   {
  $Type                            : 'UI.DataField',
  Value                            : Status,
  Label                            : 'Status',
  Criticality                      : StatusCriticality,
  ![@UI.CriticalityRepresentation] : #WithIcon
},
        {
            $Type : 'UI.DataField',
            Value : Venue_ID,
            Label : 'Venue_Name',
        },
        {
      $Type : 'UI.DataField',
      Value : Organizer_ID,        
      Label : 'Organizer',
    },
    ]
  },

  UI.FieldGroup #DateVenue: {

    Label: 'Date & Venue',

    Data: [
      { Value: StartDateTime, Label: 'Start Date & Time' },
      { Value: EndDateTime,   Label: 'End Date & Time' },
        {
            $Type : 'UI.DataField',
            Value : Venue_ID,
            Label : 'Venue_Name',
        },
      // { Value: 'Venue.Name', Label: 'Venue'}
  
    ]
  },

  UI.DataPoint #DP_Registered: {

    Value         : CurrentRegistrations,
    TargetValue   : MaxCapacity,
    Title         : 'Registered',
    Visualization : #Progress
  },

  UI.DataPoint #DP_Waitlisted: {

    Value         : WaitlistCount,
    TargetValue   : MaxCapacity,
    Title         : 'Waitlisted',
    Visualization : #Progress
  },

  UI.FieldGroup #CapacityVisual: {

    Label: 'Capacity Overview',

    Data: [

      {
        $Type  : 'UI.DataFieldForAnnotation',
        Target : '@UI.DataPoint#DP_Registered'
      },

      {
        $Type  : 'UI.DataFieldForAnnotation',
        Target : '@UI.DataPoint#DP_Waitlisted'
      },

      { Value: MaxCapacity },
      { Value: CurrentRegistrations },
      { Value: WaitlistCount }

    ]
  },

  UI.Identification: [

    {
      $Type  : 'UI.DataFieldForAction',
      Action : 'EventService.verifyRegistration',
      Label  : 'Verify Registration'
    },
    {
           $Type  : 'UI.DataFieldForAction',
          Action : 'EventService.registerNewEmployee',
          Label  : 'Register New Employee'
      },
    {
    $Type  : 'UI.DataFieldForAction',        
    Action : 'EventService.registerEmployee',
    Label  : 'Register Employee'
  },

  ],

  UI.Facets: [

    {
      $Type  : 'UI.ReferenceFacet',
      ID     : 'GeneralInfo',
      Label  : 'General Information',
      Target : '@UI.FieldGroup#GeneralInfo'
    },

    {
      $Type  : 'UI.ReferenceFacet',
      ID     : 'DateVenue',
      Label  : 'Date & Venue',
      Target : '@UI.FieldGroup#DateVenue'
    },

    {
      $Type  : 'UI.ReferenceFacet',
      ID     : 'Sessions',
      Label  : 'Sessions',
      Target : 'sessions/@UI.LineItem'
    },

    {
      $Type  : 'UI.ReferenceFacet',
      ID     : 'Registrations',
      Label  : 'Registrations',
      Target : 'registrations/@UI.LineItem#Registration'
    },
    
  ]
);

annotate EventService.Sessions with @(

  UI.HeaderInfo: {
    TypeName       : 'Session',
    TypeNamePlural : 'Sessions',
    Title          : { Value: Title },
    Description    : { Value: Speaker }
  },

  UI.LineItem: [

    { Value: Title,     Label: 'Title' },
    { Value: Speaker,   Label: 'Speaker' },
    { Value: Track,     Label: 'Track' },
    { Value: RoomNo,    Label: 'Room' },
    { Value: StartTime, Label: 'Start Time' },
    { Value: EndTime,   Label: 'End Time' }

  ],

  UI.FieldGroup #SessionDetails: {

    Label: 'Session Details',

    Data: [

      { Value: Title,        Label: 'Title' },
      { Value: Description,  Label: 'Description' },
      { Value: Speaker,      Label: 'Speaker' },
      { Value: SpeakerBio,   Label: 'Speaker Bio' },
      { Value: Track,        Label: 'Track' },
      { Value: RoomNo,       Label: 'Room' },
      { Value: StartTime,    Label: 'Start Time' },
      { Value: EndTime,      Label: 'End Time' },
      { Value: MaxAttendees, Label: 'Max Attendees' }

    ]
  },

  UI.Facets: [

    {
      $Type  : 'UI.ReferenceFacet',
      ID     : 'SessionDetails',
      Label  : 'Session Details',
      Target : '@UI.FieldGroup#SessionDetails'
    }

  ]
);

annotate EventService.EventCatering with @(

  UI.LineItem: [

    { Value: MealType,    Label: 'Meal Type' },
    { Value: Vendor,      Label: 'Vendor' },
    { Value: HeadCount,   Label: 'Head Count' },
    { Value: ScheduledAt, Label: 'Scheduled At' }

  ]
);

annotate EventService.RegistrationsView with @(

  UI.HeaderInfo: {
    TypeName       : 'Registration',
    TypeNamePlural : 'Registrations',
    Title          : { Value: EmployeeFirstName },
    Description    : { Value: EmployeeDepartment }
  },

  UI.HeaderFacets: [

    {
      $Type  : 'UI.ReferenceFacet',
      Target : '@UI.FieldGroup#EmployeeDetails'
    }

  ],

  UI.FieldGroup #EmployeeDetails: {

    Data: [

      { Value: EmployeeFirstName,  Label: 'First Name' },
      { Value: EmployeeLastName,   Label: 'Last Name' },
      { Value: EmployeeDepartment, Label: 'Department' },
      { Value: EmployeeEmail,      Label: 'Email' }

    ]
  },

  UI.LineItem #Registration: [

    { Value: RegistrationDate, Label: 'Registration Date' },

    {
      $Type : 'UI.DataField',
      Value : Status,
      Label : 'Status'
    },
  
    { Value: EmployeeFirstName,  Label: 'First Name' },
    { Value: EmployeeLastName,   Label: 'Last Name' },
    { Value: EmployeeDepartment, Label: 'Department' },
    { Value: DietaryNotes,       Label: 'Dietary Notes' },
    { Value: SpecialNeeds,       Label: 'Special Needs' }

  ]
);



annotate EventService.Events with {
   
      Venue @(
        Common.Text : Venue.Name,
        Common.TextArrangement : #TextOnly,
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Venues',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterIn',
                    LocalDataProperty : Venue_ID,
                    ValueListProperty : 'ID',
                },
                {
                    $Type : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty : 'Name',
                },
            ],
            Label : 'Venue Name',
        },
        Common.ValueListWithFixedValues : false,
    );

   
    Organizer @(
        Common.Text : Organizer.FirstName,
        Common.TextArrangement : #TextOnly,
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Employees',
            Parameters : [
                {
                    $Type             : 'Common.ValueListParameterOut',
                    LocalDataProperty : Organizer_ID,
                    ValueListProperty : 'ID',
                },
                {
                    $Type             : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty : 'FirstName',
                },
                {
                    $Type             : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty : 'LastName',
                },
            ],
            Label : 'Organizer',
        },
        Common.ValueListWithFixedValues : false,
    )
    
};
annotate EventService.Events actions {
  registerEmployee(
    employeeId @(
      Common.ValueList : {
        $Type          : 'Common.ValueListType',
        CollectionPath : 'Employees',
        Parameters     : [
          {
            $Type             : 'Common.ValueListParameterOut',
            LocalDataProperty : employeeId,
            ValueListProperty : 'ID'
          },
          {
            $Type             : 'Common.ValueListParameterDisplayOnly',
            ValueListProperty : 'FirstName'
          },
          {
            $Type             : 'Common.ValueListParameterDisplayOnly',
            ValueListProperty : 'LastName'
          },
          {
            $Type             : 'Common.ValueListParameterDisplayOnly',
            ValueListProperty : 'Email'
          }
        ]
      },
      Common.ValueListWithFixedValues : false
    )
  )
};



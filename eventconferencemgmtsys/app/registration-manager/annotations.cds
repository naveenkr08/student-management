using RegistrationService from '../../srv/registration-service';

annotate RegistrationService.Registrations with @(

  UI.HeaderInfo: {
    TypeName       : 'Registration',
    TypeNamePlural : 'Registrations',
    Title          : { Value: Event.Title },
    Description    : { Value: Status }
  },

  UI.SelectionFields: [ Status, RegistrationDate ],

  UI.LineItem: [
    { Value: Event.Title,         Label: 'Event'         },
    { Value: Event.StartDateTime, Label: 'Event Date'    },
    { Value: Event.EventType,     Label: 'Event Type'    },
    { Value: Employee.FirstName,  Label: 'First Name'    },
    { Value: Employee.LastName,   Label: 'Last Name'     },
    { Value: Employee.Department, Label: 'Department'    },
    { Value: RegistrationDate,    Label: 'Registered On' },
    {
      Value       : Status,
      Label       : 'Status',
      Criticality : {
        $edmJson: {
          $If: [
            { $Eq: [{ $Path: 'Status' }, 'CANCELLED']  }, 1,
            { $If: [
              { $Eq: [{ $Path: 'Status' }, 'WAITLISTED'] }, 2,
              { $If: [
                { $Eq: [{ $Path: 'Status' }, 'CONFIRMED'] }, 3,
                0
              ]}
            ]}
          ]
        }
      }
    }
  ],

  UI.FieldGroup #RegistrationDetails: {
    Label: 'Registration Details',
    Data: [
      { Value: Event.Title,         Label: 'Event'             },
      { Value: Event.StartDateTime, Label: 'Event Date'        },
      { Value: Employee.FirstName,  Label: 'First Name'        },
      { Value: Employee.LastName,   Label: 'Last Name'         },
      { Value: Employee.Department, Label: 'Department'        },
      { Value: RegistrationDate,    Label: 'Registration Date' },
      { Value: Status,              Label: 'Status'            },
      { Value: DietaryNotes,        Label: 'Dietary Notes'     },
      { Value: SpecialNeeds,        Label: 'Special Needs'     }
    ]
  },

  UI.FieldGroup #EventInfo: {
    Label: 'Event Information',
    Data: [
      { Value: Event.EventCode,            Label: 'Event Code'        },
      { Value: Event.Title,                Label: 'Event Title'       },
      { Value: Event.EventType,            Label: 'Type'              },
      { Value: Event.StartDateTime,        Label: 'Start Date'        },
      { Value: Event.EndDateTime,          Label: 'End Date'          },
      { Value: Event.MaxCapacity,          Label: 'Max Capacity'      },
      { Value: Event.CurrentRegistrations, Label: 'Registered'        },
      { Value: Event.WaitlistCount,        Label: 'Waitlisted'        },
      { Value: Event.Status,               Label: 'Event Status'      },
      {
        Value       : Event.CapacityIndicator,
        Label       : 'Capacity Indicator',
        Criticality : Event.CapacityStatus
      }
    ]
  },

  UI.Facets: [
    {
      $Type  : 'UI.ReferenceFacet',
      ID     : 'RegistrationDetails',
      Label  : 'Registration Details',
      Target : '@UI.FieldGroup#RegistrationDetails'
    },
    {
      $Type  : 'UI.ReferenceFacet',
      ID     : 'Feedback',
      Label  : 'Post Event Feedback',
      Target : 'feedback/@UI.FieldGroup#FeedbackForm'
    },
    {
      $Type  : 'UI.ReferenceFacet',
      ID     : 'EventInfo',
      Label  : 'Event Information',
      Target : '@UI.FieldGroup#EventInfo'
    }
  ],

  UI.Identification: [
    {
      $Type  : 'UI.DataFieldForAction',
      Action : 'RegistrationService.cancelRegistration',
      Label  : 'Cancel Registration'
    },
    {
      $Type  : 'UI.DataFieldForAction',
      Action : 'RegistrationService.Register',
      Label  : 'Re-Register'
    },
    {
      $Type  : 'UI.DataFieldForAction',
      Action : 'RegistrationService.submitFeedback',
      Label  : 'Submit Feedback'
    }
  ]
);

annotate RegistrationService.Registrations with {
  RegistrationDate @title: 'Registration Date';
  Status           @title: 'Status';
  DietaryNotes     @title: 'Dietary Notes' @UI.MultiLineText;
  SpecialNeeds     @title: 'Special Needs' @UI.MultiLineText;
};


annotate RegistrationService.EventFeedback with {
  Registration       @title: 'Registration';
  OverallRating      @title: 'Overall Rating (1-5)';
  ContentRating      @title: 'Content Rating (1-5)';
  SpeakerRating      @title: 'Speaker Rating (1-5)';
  VenueRating        @title: 'Venue Rating (1-5)';
  OrganisationRating @title: 'Organisation Rating (1-5)';
  Comments           @title: 'Comments'          @UI.MultiLineText;
  isAnonymous        @title: 'Submit Anonymously';
  SubmittedAt        @title: 'Submitted At'       @readonly;
};

annotate RegistrationService.EventFeedback with @(

  UI.HeaderInfo: {
    TypeName       : 'Feedback',
    TypeNamePlural : 'Feedback',
    Title          : { Value: Registration.Event.Title },
    Description    : { Value: SubmittedAt }
  },

  UI.FieldGroup #FeedbackForm: {
    Label: 'Post Event Feedback',
    Data: [
      { Value: OverallRating,      Label: 'Overall Rating (1-5)'      },
      { Value: ContentRating,      Label: 'Content Rating (1-5)'      },
      { Value: SpeakerRating,      Label: 'Speaker Rating (1-5)'      },
      { Value: VenueRating,        Label: 'Venue Rating (1-5)'        },
      { Value: OrganisationRating, Label: 'Organisation Rating (1-5)' },
      { Value: Comments,           Label: 'Comments'                  },
      { Value: isAnonymous,        Label: 'Submitted Anonymously'     },
      { Value: SubmittedAt,        Label: 'Submitted At'              }
    ]
  },

  UI.Facets: [{
    $Type  : 'UI.ReferenceFacet',
    Label  : 'Feedback Details',
    Target : '@UI.FieldGroup#FeedbackForm'
  }],

  UI.LineItem: [
    { Value: Registration.Event.Title, Label: 'Event'               },
    { Value: OverallRating,            Label: 'Overall Rating'      },
    { Value: ContentRating,            Label: 'Content Rating'      },
    { Value: SpeakerRating,            Label: 'Speaker Rating'      },
    { Value: VenueRating,              Label: 'Venue Rating'        },
    { Value: OrganisationRating,       Label: 'Organisation Rating' },
    { Value: Comments,                 Label: 'Comments'            },
    { Value: SubmittedAt,              Label: 'Submitted At'        }
  ]
);
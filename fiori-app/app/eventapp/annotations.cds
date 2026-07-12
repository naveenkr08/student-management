using MyService as service from '../../srv/service';
annotate service.Events with @(
    UI.FieldGroup #GeneratedGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : 'eventName',
                Value : eventName,
            },
            {
                $Type : 'UI.DataField',
                Label : 'description',
                Value : description,
            },
            {
                $Type : 'UI.DataField',
                Label : 'category',
                Value : category,
            },
            {
                $Type : 'UI.DataField',
                Label : 'startDate',
                Value : startDate,
            },
            {
                $Type : 'UI.DataField',
                Label : 'endDate',
                Value : endDate,
            },
            {
                $Type : 'UI.DataField',
                Label : 'location',
                Value : location,
            },
            {
                $Type : 'UI.DataField',
                Label : 'capacity',
                Value : capacity,
            },
            {
                $Type : 'UI.DataField',
                Label : 'availableSeats',
                Value : availableSeats,
            },
            {
                $Type : 'UI.DataField',
                Label : 'status',
                Value : status,
            },
        ],
    },
    UI.Facets : [
        {
            $Type : 'UI.ReferenceFacet',
            ID : 'GeneratedFacet1',
            Label : 'General Information',
            Target : '@UI.FieldGroup#GeneratedGroup',
        },
        {
            $Type:'UI.ReferenceFacet',
            ID:'RegistrationsFacet',
            Label:'Registrations',
            Target : 'registrations/@UI.LineItem',
        },
        {
        $Type:'UI.ReferenceFacet',
        ID:'OrganizerFacet',
        Label:'Organizer',
        Target : 'organizer/@UI.FieldGroup#OrganizerGroup',
    }
    ],
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : 'eventName',
            Value : eventName,
        },
        {
            $Type : 'UI.DataField',
            Label : 'description',
            Value : description,
        },
        {
            $Type : 'UI.DataField',
            Label : 'category',
            Value : category,
        },
        {
            $Type : 'UI.DataField',
            Label : 'startDate',
            Value : startDate,
        },
        {
            $Type : 'UI.DataField',
            Label : 'endDate',
            Value : endDate,
        },
    ],
);

annotate service.Registrations with @(
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : 'participantName',
            Value : participantName,
        },
        {
            $Type : 'UI.DataField',
            Label : 'email',
            Value : email,
        },
        {
            $Type : 'UI.DataField',
            Label : 'mobile',
            Value : mobile,
        },
        {
            $Type : 'UI.DataField',
            Label : 'registrationDate',
            Value : registrationDate,
        },
        {
            $Type : 'UI.DataField',
            Label : 'paymentStatus',
            Value : paymentStatus,
        },
        {
            $Type : 'UI.DataField',
            Label : 'attendanceStatus',
            Value : attendanceStatus,
        },
    ],
);


annotate service.Organizers with @(
    UI.FieldGroup #OrganizerGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            { $Type : 'UI.DataField', Label : 'Organizer Name', Value : organizerName },
            { $Type : 'UI.DataField', Label : 'Email', Value : email },
            { $Type : 'UI.DataField', Label : 'Mobile', Value : mobile },
            { $Type : 'UI.DataField', Label : 'Organization', Value : organization },
        ],
    }
);
annotate service.Events with {
    organizer @Common.ValueList : {
        $Type : 'Common.ValueListType',
        CollectionPath : 'Organizers',
        Parameters : [
            {
                $Type : 'Common.ValueListParameterInOut',
                LocalDataProperty : organizer_ID,
                ValueListProperty : 'ID',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'organizerName',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'email',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'mobile',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'organization',
            },
        ],
    }
};

annotate service.Events with {
    venue @Common.ValueList : {
        $Type : 'Common.ValueListType',
        CollectionPath : 'Venues',
        Parameters : [
            {
                $Type : 'Common.ValueListParameterInOut',
                LocalDataProperty : venue_ID,
                ValueListProperty : 'ID',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'venueName',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'city',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'state',
            },
            {
                $Type : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'address',
            },
        ],
    }
};


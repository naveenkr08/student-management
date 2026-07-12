using MyService as service from '../../srv/service';
annotate service.Student with @(
    UI.FieldGroup #GeneratedGroup : {
        $Type : 'UI.FieldGroupType',
        Data : [
            {
                $Type : 'UI.DataField',
                Label : 'ID',
                Value : ID,
            },
            {
                $Type : 'UI.DataField',
                Label : 'studentname',
                Value : studentname,
            },
            {
                $Type : 'UI.DataField',
                Label : 'studentage',
                Value : studentage,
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
      $Type  : 'UI.ReferenceFacet',
      ID     : 'Courses',
      Label  : 'Courses',
      Target : 'course/@UI.LineItem'
    },
   
    ],
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : 'ID',
            Value : ID,
        },
        {
            $Type : 'UI.DataField',
            Label : 'studentname',
            Value : studentname,
        },
        {
            $Type : 'UI.DataField',
            Label : 'studentage',
            Value : studentage,
        },
       
    ],
);

annotate service.Course with @UI.LineItem : [
    {
        $Type : 'UI.DataField',
        Label : 'Course ID',
        Value : ID
    },
    {
        $Type:'UI.DataField',
        Label:'Coursename',
        Value:coursename
    },
    {
        $Type : 'UI.DataField',
        Label : 'Session',
        Value : session
    },
  
];

annotate service.Course with {
    coursename @(
        Common.ValueList : {
            $Type : 'Common.ValueListType',
            CollectionPath : 'Course',
            Parameters : [
                {
                    $Type : 'Common.ValueListParameterOut',
                    LocalDataProperty : coursename,
                    ValueListProperty : 'coursename',
                },
            ],
        },
        Common.ValueListWithFixedValues : false
)};


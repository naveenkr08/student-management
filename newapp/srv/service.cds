using { hello } from '../db/schema';

service MyService {
   
   @odata.draft.enabled
    entity Student as projection on hello.Student{
        *,
        course:redirected to Course
    }
    actions{
    action addCourse() returns Course;
}

    entity Course as projection on hello.Course;

  type Locations {
    latitude  : Decimal(9,6);
    longitude : Decimal(9,6);
    address   : String;
    location  : String;
    district  : String;
    state     : String;
    pincode   : String;
    country   : String;
}

type LatAndLong{
  latitude:String;
  longitude:String;
}

function getLatitudeAndLongitude(cityname:String) returns LatAndLong



}
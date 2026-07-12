namespace hello;

entity LocalAddress{
    key AddressID:String;
    key Person:String;
    key OrdinalNumber:String;
    EmailAddress:String;
}

entity Users {
    key userId : String;
    name       : String;
    email      : String;   
}
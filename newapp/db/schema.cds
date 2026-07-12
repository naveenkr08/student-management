namespace hello;

entity Student{
    key ID:Integer;
    studentname:String;
    studentage:Integer;
    course:Association to many Course on course.student=$self;

}

entity Course{
    key ID:Integer;
    coursename:String;
    session:String;
    student:Association to Student;
}
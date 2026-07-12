namespace hello;

entity Authors {
    key ID          : Integer;
    authorName      : String(100);
    email           : String(100);

    books           : Association to many Books
                        on books.author = $self;
}

entity Books {
    key ID          : Integer;
    title           : String(200);
    genre           : String(50);
    publishDate     : Date;

    status          : String(20);   
    submittedBy     : String(100);
    approvedBy      : String(100);

    remarks         : String(255);

    author          : Association to Authors;
}
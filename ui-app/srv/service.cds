using { hello } from '../db/schema';

service MyService {
 
    entity Authors as projection on hello.Authors;
    entity Books as projection on hello.Books;

}
using { API_BUSINESS_PARTNER as s4 } from './external/API_BUSINESS_PARTNER';
using {hello as db} from '../db/schema';

service MyService {
   
   @cds.persistence.skip
    entity EmailAddress as projection on s4.A_AddressEmailAddress;

    entity LocalAddress as projection on db.LocalAddress;

    entity Users as projection on db.Users;

    function transferData() returns String;

  

}
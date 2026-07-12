using {eventmanagement} from '../db/schema';

service MyService {
  


   @odata.draft.enabled
    entity Events as projection on eventmanagement.Events
        actions {
            action OpenOrganizer();
        };

  entity Registrations as projection on eventmanagement.Registrations;
  
  @odata.draft.enabled
  entity Organizers as projection on eventmanagement.Organizers;
  entity Venues as projection on eventmanagement.Venues;


    

}
using { hello } from '../db/schema';



service MyService {

    entity Students as projection on hello.Student;


}
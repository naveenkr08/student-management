const cds =require("@sap/cds");
const { INSERT, SELECT } = require("@sap/cds/lib/ql/cds-ql");

module.exports=cds.service.impl(async function(){

    const { Events, Organizers }=this.entities;

    this.on('createOrganizer', Events, async(req)=>{
        const ID =req.params[0].ID;

        const data={
            ID:req.data.ID,
           organizerName :req.data.organizerName,
           email:req.data.email,
          mobile:req.data.mobile,
           organization:req.data.organization
        }

        await INSERT.into(Organizers).entries(data);

        const event=await SELECT.one.from(Events).where( { ID: ID });
        event.organizer=data.ID;
        await UPDATE(Events).set({organizer_ID:data.ID }).where( { ID: ID });
        
        return await SELECT.one.from(Events).where( { ID: ID });
    })
    
})
const cds =require("@sap/cds");
const { SELECT, UPSERT } = require("@sap/cds/lib/ql/cds-ql");

module.exports=cds.service.impl(async function (){
    const {EmailAddress, Users, LocalAddress }=this.entities;

    const s4=await cds.connect.to("API_BUSINESS_PARTNER");

    this.on("READ",EmailAddress, async(req)=>{
        return s4.run(req.query);
    })
    
   this.on("READ",Users,async(req)=>{
     const data=await SELECT.from(Users);
     if(Array.isArray(data)){
        for(const item of data){
            let ext=await s4.run(SELECT.one.from(EmailAddress).where({ AddressID:item.email }));
            if(ext){
                item.email=ext.EmailAddress;
            }
        }
        return data;

     }
   })

   this.on("transferData",async(req)=>{
      const data=await s4.run(SELECT.from(EmailAddress));
      if(Array.isArray(data)){
        const datas=data.map((item)=>{
            return(
                {
                    AddressID:item.AddressID,
                    Person:item.Person,
                    OrdinalNumber:item.OrdinalNumber,
                    EmailAddress:item.EmailAddress
                }
            )
        })
        console.log(datas);
        
        await UPSERT.into(LocalAddress).entries(datas);
    }
    return "Data transferred successfully";



      
   })


       
})
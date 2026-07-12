const cds=require("@sap/cds");
const { format } = require("@sap/cds/lib/utils/cds-utils");

module.exports=cds.service.impl(async function(){
    const { Student,Course }=this.entities;

     const API_KEY = process.env.API_KEY || 'pk.1daf6c54201af8e8df066cd3893406d4'; // ← add this
    const locationIQ = await cds.connect.to('LocationIQ_API');

    this.on('getLatitudeAndLongitude', async (req) => {
        const { cityname } = req.data;
        if (!cityname) {
            return req.error(400, 'City is not available');
        }
        try {
            const response = await locationIQ.get(
                `/v1/search?key=${API_KEY}&q=${encodeURIComponent(cityname)}&format=json`
            );

            if (!response || response.length === 0)
                return req.error(404, 'Latitude and Longitude not found');

            return {
                latitude: String(response[0].lat),
                longitude: String(response[0].lon)
            };
        } catch (err) {
            console.error('ERROR:', err.message);
            return req.error(500, 'External API Error');
        }
    });

    })

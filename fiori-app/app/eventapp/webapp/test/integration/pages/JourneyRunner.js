sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"ea/eventapp/test/integration/pages/EventsList.gen",
	"ea/eventapp/test/integration/pages/EventsObjectPage.gen",
	"ea/eventapp/test/integration/pages/RegistrationsObjectPage.gen"
], function (JourneyRunner, EventsListGenerated, EventsObjectPageGenerated, RegistrationsObjectPageGenerated) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('ea/eventapp') + '/test/flp.html#app-preview',
        pages: {
			onTheEventsListGenerated: EventsListGenerated,
			onTheEventsObjectPageGenerated: EventsObjectPageGenerated,
			onTheRegistrationsObjectPageGenerated: RegistrationsObjectPageGenerated
        },
        async: true
    });

    return runner;
});


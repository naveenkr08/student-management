sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"org/organizerapp/test/integration/pages/OrganizersList.gen",
	"org/organizerapp/test/integration/pages/OrganizersObjectPage.gen",
	"org/organizerapp/test/integration/pages/EventsObjectPage.gen"
], function (JourneyRunner, OrganizersListGenerated, OrganizersObjectPageGenerated, EventsObjectPageGenerated) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('org/organizerapp') + '/test/flp.html#app-preview',
        pages: {
			onTheOrganizersListGenerated: OrganizersListGenerated,
			onTheOrganizersObjectPageGenerated: OrganizersObjectPageGenerated,
			onTheEventsObjectPageGenerated: EventsObjectPageGenerated
        },
        async: true
    });

    return runner;
});


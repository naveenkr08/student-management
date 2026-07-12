sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"com/eventmgmt/eventmanager/test/integration/pages/EventsList",
	"com/eventmgmt/eventmanager/test/integration/pages/EventsObjectPage",
	"com/eventmgmt/eventmanager/test/integration/pages/SessionsObjectPage"
], function (JourneyRunner, EventsList, EventsObjectPage, SessionsObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('com/eventmgmt/eventmanager') + '/test/flp.html#app-preview',
        pages: {
			onTheEventsList: EventsList,
			onTheEventsObjectPage: EventsObjectPage,
			onTheSessionsObjectPage: SessionsObjectPage
        },
        async: true
    });

    return runner;
});


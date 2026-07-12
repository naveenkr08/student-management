sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"com/eventmgmt/registrationmanager/test/integration/pages/RegistrationsList",
	"com/eventmgmt/registrationmanager/test/integration/pages/RegistrationsObjectPage",
	"com/eventmgmt/registrationmanager/test/integration/pages/SessionPreferencesObjectPage"
], function (JourneyRunner, RegistrationsList, RegistrationsObjectPage, SessionPreferencesObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('com/eventmgmt/registrationmanager') + '/test/flp.html#app-preview',
        pages: {
			onTheRegistrationsList: RegistrationsList,
			onTheRegistrationsObjectPage: RegistrationsObjectPage,
			onTheSessionPreferencesObjectPage: SessionPreferencesObjectPage
        },
        async: true
    });

    return runner;
});


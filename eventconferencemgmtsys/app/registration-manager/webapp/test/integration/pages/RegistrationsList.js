sap.ui.define(['sap/fe/test/ListReport'], function(ListReport) {
    'use strict';

    var CustomPageDefinitions = {
        actions: {},
        assertions: {}
    };

    return new ListReport(
        {
            appId: 'com.eventmgmt.registrationmanager',
            componentId: 'RegistrationsList',
            contextPath: '/Registrations'
        },
        CustomPageDefinitions
    );
});
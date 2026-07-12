sap.ui.define([
    "sap/ushell/Container"
], function (Container) {
    "use strict";

    return {

        onCreateOrganizer: async function (oContext) {

            if (!oContext) {
                return;
            }

            const oNavigationService = await Container.getServiceAsync("Navigation");

            oNavigationService.navigate({
                target: {
                    semanticObject: "Organizer",
                    action: "create"
                },
                params: {
                    eventID: oContext.getProperty("ID")
                }
            });
        }

    };
});
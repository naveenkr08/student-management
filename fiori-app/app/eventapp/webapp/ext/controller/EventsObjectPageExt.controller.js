sap.ui.define([
    "sap/ui/core/mvc/ControllerExtension"
], function (ControllerExtension) {
    "use strict";

    return ControllerExtension.extend("ea.eventapp.ext.controller.EventsObjectPageExt", {

        onCreateOrganizer: function () {

            const oContext = this.base.getExtensionAPI().getBindingContext();

            sap.ushell.Container
                .getService("CrossApplicationNavigation")
                .toExternal({
                    target: {
                        semanticObject: "Organizer",
                        action: "create"
                    },
                    params: {
                        eventID: oContext.getProperty("ID")
                    }
                });
        }

    });

});
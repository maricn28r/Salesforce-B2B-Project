({
    doInit : function(component, event, helper) {
        helper.loadSettings(component);
    },
    
    handleSaveSettings : function(component, event, helper) {
        helper.saveSettings(component);
    }
})
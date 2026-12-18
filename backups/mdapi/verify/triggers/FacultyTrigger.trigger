trigger FacultyTrigger on Faculty__c (before insert, before update) {

    if (Trigger.isBefore && Trigger.isInsert) {
        FacultyTriggerHandler.beforeInsert(Trigger.new);
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        FacultyTriggerHandler.beforeUpdate(Trigger.new);
    }
}
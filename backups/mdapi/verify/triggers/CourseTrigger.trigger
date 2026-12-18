trigger CourseTrigger on Course__c (before insert, before update) {

    if (Trigger.isBefore && Trigger.isInsert) {
        CourseTriggerHandler.beforeInsert(Trigger.new);
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        CourseTriggerHandler.beforeUpdate(Trigger.new);
    }
}
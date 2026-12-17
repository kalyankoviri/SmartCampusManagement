trigger ClassScheduleTrigger on Class_Schedule__c (before insert, before update) {

    if (Trigger.isBefore && Trigger.isInsert) {
        ClassScheduleTriggerHandler.beforeInsert(Trigger.new);
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        ClassScheduleTriggerHandler.beforeUpdate(Trigger.new);
    }
}

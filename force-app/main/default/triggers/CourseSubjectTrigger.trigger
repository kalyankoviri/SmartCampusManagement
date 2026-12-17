
trigger CourseSubjectTrigger on Course_Subject__c (before insert, before update) {

    if (Trigger.isBefore && Trigger.isInsert) {
        CourseSubjectTriggerHandler.beforeInsert(Trigger.new);
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        CourseSubjectTriggerHandler.beforeUpdate(Trigger.new);
    }
}

trigger FacultyTrigger on Faculty__c (before insert, after insert, before update, after update, before delete, after delete, after undelete) { new FacultyTriggerHandler().run(); }

trigger ExaminationTrigger on Examination__c (before insert, after insert, before update, after update, before delete, after delete, after undelete) { new ExaminationTriggerHandler().run(); }

trigger CompanyTrigger on Company__c (before insert, after insert, before update, after update, before delete, after delete, after undelete) { new CompanyTriggerHandler().run(); }

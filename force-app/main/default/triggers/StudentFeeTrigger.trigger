trigger StudentFeeTrigger on Student_Fee__c (before insert, after insert, before update, after update, before delete, after delete, after undelete) { new StudentFeeTriggerHandler().run(); }

trigger FeeStructureTrigger on Fee_Structure__c (before insert, after insert, before update, after update, before delete, after delete, after undelete) { new FeeStructureTriggerHandler().run(); }

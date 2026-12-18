trigger JobPostingTrigger on Job_Posting__c (before insert, after insert, before update, after update, before delete, after delete, after undelete) { new JobPostingTriggerHandler().run(); }

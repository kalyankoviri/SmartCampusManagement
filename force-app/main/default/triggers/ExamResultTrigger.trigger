trigger ExamResultTrigger on Exam_Result__c (before insert, after insert, before update, after update, before delete, after delete, after undelete) { new ExamResultTriggerHandler().run(); }

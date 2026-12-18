public class BatchApexExample implements Database.Batchable<sObject>{
    
   //start method
    public Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator('SELECT ID,NAME FROM Account');
    }
    //Execute
    public void execute(Database.BatchableContext bc,List<Account>Scope){
        List<Account> accList=new List<Account>();
        for(Account acc:Scope){
            acc.Name=acc.Name + 'Batch';
            accList.add(acc);
        }
        update accList;
    }
    //Finish
    public void finish(Database.BatchableContext bc){
        System.debug('Completed');
    }
}
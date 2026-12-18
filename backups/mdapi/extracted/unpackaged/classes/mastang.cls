public class mastang {
    public static void updateAccount(set<ID>accIds){
        
        List <Account> accList = [
            Select Id from Account where Id IN:accIds
        ];
            for(Account acc :accList){
                acc.Description ='Updated by mastang';
            }
        update accList;
    }

}
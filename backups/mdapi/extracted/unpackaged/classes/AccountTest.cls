@istest
public class AccountTest {
    @istest
    public static void accprocess(){
        AccountClass.accprocess();
        Account acc =[SELECT ID ,NAME from Account where NAME ='Test Account' ];
        System.assertEquals('Test Account', acc.Name);
    }
}
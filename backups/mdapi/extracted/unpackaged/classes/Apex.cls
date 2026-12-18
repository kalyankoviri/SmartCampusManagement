public class Apex {
    public static void Example(){
        
        try {
    List<Account> bankingAccounts = [
        SELECT Id, Name, Description, Industry 
        FROM Account 
        WHERE Industry = 'Banking'
    ];

    if (!bankingAccounts.isEmpty()) {
        System.debug('Total Banking Accounts found: ' + bankingAccounts.size());
        
        for (Account acc : bankingAccounts) {
            System.debug('Account ID: ' + acc.Id);
            System.debug('Account Name: ' + acc.Name);
            System.debug('Description: ' + acc.Description);
            System.debug('Industry: ' + acc.Industry);
            System.debug('-----------------------------------');
        }
    } else {
        System.debug('No Banking Accounts found.');
    }
} catch (Exception e) {
    System.debug('Error executing query: ' + e.getMessage());
}
    }

}
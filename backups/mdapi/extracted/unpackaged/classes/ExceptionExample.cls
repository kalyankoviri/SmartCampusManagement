public class ExceptionExample {
    public static void method1(){
        try{
            Account acc =new Account();
            insert acc;
        }
        catch (Exception e){
            System.debug('error');
        }
        
    }

}
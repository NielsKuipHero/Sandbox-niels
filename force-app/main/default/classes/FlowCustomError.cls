public class FlowCustomError {
    
    public class CustomFlowException extends Exception {}
    
    @InvocableMethod(label='Throw Custom Flow Exception')
    public static void throwCustomFlowException(Inputs[] input){
        throw createCustomException(input[0].message);
    }
    
    public class Inputs{
        @InvocableVariable(label='Error message')
        public string message;
    }  

    static CustomFlowException createCustomException(String message) {
        CustomFlowException ex = new CustomFlowException(message);
        ex.setMessage(message);
        return ex;
    }
}
public class CreateUserQueueable implements Queueable {
    private List<User> users;
    
    public CreateUserQueueable(List<User> users) {
        this.users = users;
    }
    
    public void execute(QueueableContext context) {
        insert users;
    }
}
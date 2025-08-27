global inherited sharing class Stack {
    global class StackException extends Exception {}
    private List<Object> items;
    
    public Stack() {
        items = new List<Object>();
    }
    
    public void push(Object item) {
        items.add(item);
    }
    
    public Object pop() {
        if (isEmpty()) {
            throw new StackException('Stack is empty');
        }
        return items.remove(items.size() - 1);
    }
    
    public Object peek() {
        if (isEmpty()) {
            throw new StackException('Stack is empty');
        }
        return items[items.size() - 1];
    }
    
    public Boolean isEmpty() {
        return items.isEmpty();
    }

    public Integer size() {
        return items.size();
    }
}
import { LightningElement, wire, api } from 'lwc';
import getCurrentUser from '@salesforce/apex/UserInfoController.getCurrentUser';

export default class UserGreeting extends LightningElement {
    @api greetingText = 'Hello, @UserFirstname@!';
    userName;
    
    get parsedGreeting() {
        const withUsername = this.greetingText.replace('@UserFirstname@', this.userName || 'Guest');
        return withUsername.replace(/\n/g, '<br>');
    }

    @wire(getCurrentUser)
    wiredUser({ error, data }) {
        if (data) {
            this.userName = data.FirstName || data.Name || 'Guest';
            // console.log('User data received:', data);
        } else if (error) {
            this.userName = 'Guest';
            console.error('Error fetching user:', error);
        }
    }
}
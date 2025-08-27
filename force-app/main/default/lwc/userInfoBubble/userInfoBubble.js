import { LightningElement, track, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
import USER_ID from '@salesforce/user/Id';
import NAME_FIELD from '@salesforce/schema/User.Name';
import isGuest from '@salesforce/user/isGuest';
import Logout from '@salesforce/label/c.Logout';
import guestLabel from '@salesforce/label/c.Guest';

export default class UserInfoBubble extends NavigationMixin(LightningElement) {
    isMenuOpen = false;
    userName = guestLabel;
    isGuestUser = isGuest;
    logoutLabel = Logout;
    guestLabel = guestLabel;
    // Hide the entire component if user is not logged in
    get showComponent() {
        return !this.isGuestUser;
    }

    @wire(getRecord, {
        recordId: USER_ID,
        fields: [NAME_FIELD]
    })
    wireuser({error,data}) {
        if (data) {
            this.userName = data.fields.Name.value;
        } else if (error) {
            console.error('Error loading user data:', error);
            this.userName = this.guestLabel;
        }
    }

    get submenuClass() {
        return `submenu ${this.isMenuOpen ? 'visible' : ''}`;
    }

    toggleMenu(event) {
        event.stopPropagation();
        this.isMenuOpen = !this.isMenuOpen;
    }

    // Add click outside handling to close the menu
    connectedCallback() {
        window.addEventListener('click', this.handleClickOutside.bind(this));
    }

    disconnectedCallback() {
        window.removeEventListener('click', this.handleClickOutside.bind(this));
    }

    handleClickOutside(event) {
        const userMenuContainer = this.template.querySelector('.user-menu-container');
        if (!userMenuContainer.contains(event.target)) {
            this.isMenuOpen = false;
        }
    }

    handleLogout() {
        // Navigate to the login page after logout
        window.location.href = 'https://heroint.my.site.com/portal/secur/logout.jsp?retUrl=/portal/login';
    }
}
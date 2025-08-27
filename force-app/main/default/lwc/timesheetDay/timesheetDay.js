import { LightningElement, api, track } from 'lwc';

export default class TimesheetDay extends LightningElement {
    @api isModal = false; // Controls whether to render as modal or normal component
    @api isOpen = false;  // Controls visibility when in modal mode
    @api dayData;         // Data for the specific day
    
    @track registrations = []; // Hour registrations for this day
    
    connectedCallback() {
        // Initialize registrations if dayData is provided
        if (this.dayData && this.dayData.registrations) {
            this.registrations = [...this.dayData.registrations];
        }
    }
    
    @api
    show() {
        this.isOpen = true;
    }
    
    @api
    hide() {
        this.isOpen = false;
    }
    
    handleClose() {
        this.hide();
        // Dispatch a close event so parent components can react if needed
        this.dispatchEvent(new CustomEvent('close'));
    }
    
    handleBackdropClick(event) {
        // Only close if the backdrop itself was clicked (not its children)
        if (event.target === event.currentTarget) {
            this.handleClose();
        }
    }
    
    handleRegistrationClick(event) {
        // Get the registration data from the clicked element
        const index = event.currentTarget.dataset.index;
        const registration = this.registrations[index];
        
        // Dispatch an event to open the edit modal
        this.dispatchEvent(new CustomEvent('editregistration', {
            detail: {
                registration: registration,
                dayData: this.dayData
            }
        }));
    }
    
    handleAddRegistration() {
        // Dispatch an event to open the edit modal with a new registration
        this.dispatchEvent(new CustomEvent('addregistration', {
            detail: {
                dayData: this.dayData
            }
        }));
    }
    
    handleSave() {
        // Process save logic
        // ...
        
        // Dispatch save event with the data
        this.dispatchEvent(new CustomEvent('save', {
            detail: {
                registrations: this.registrations,
                dayData: this.dayData
            }
        }));
        
        // Close the modal if in modal mode
        if (this.isModal) {
            this.hide();
        }
    }
}
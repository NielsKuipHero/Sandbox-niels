import { LightningElement, api, track, wire } from 'lwc';
import createProfessionalUserFromCandidate from '@salesforce/apex/CandidateFunctions.createProfessionalPortalUserFromCandidate';
import createProfessionalUserFromContact from '@salesforce/apex/CandidateFunctions.createProfessionalPortalUserFromContact';
import getCandidateCreationSummary from '@salesforce/apex/PlacementFunctions.getCandidateCreationSummary';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { NavigationMixin } from 'lightning/navigation';
import CANDIDATE_EMAIL_FIELD from '@salesforce/schema/cxsrec__cxsCandidate__c.cxsrec__E_mail_address__c';
import CANDIDATE_FIRST_NAME_FIELD from '@salesforce/schema/cxsrec__cxsCandidate__c.cxsrec__First_name__c';
import CANDIDATE_PREFIX_FIELD from '@salesforce/schema/cxsrec__cxsCandidate__c.cxsrec__Last_name_prefix__c';
import CANDIDATE_LAST_NAME_FIELD from '@salesforce/schema/cxsrec__cxsCandidate__c.cxsrec__Last_name__c';
import VENDOR_NAME_FIELD from '@salesforce/schema/Inkooprelatie__c.Name';
import VENDOR_TYPE_FIELD from '@salesforce/schema/Inkooprelatie__c.Type__c';
import LABEL_CANCEL from '@salesforce/label/c.Cancel';
import LABEL_CLOSE from '@salesforce/label/c.Close';
import LABEL_TITLE from '@salesforce/label/c.Activate_portal_user';
import LABEL_CONFIRM from '@salesforce/label/c.Confirm';
import LABEL_ACTIVATE_USER from '@salesforce/label/c.Activate_user';
import LABEL_NAME from '@salesforce/label/c.Name';
import LABEL_EMAIL from '@salesforce/label/c.Email';
import LABEL_ERROR from '@salesforce/label/c.Error';
import LABEL_SUCCESS from '@salesforce/label/c.Success';
import LABEL_USER_CREATED from '@salesforce/label/c.User_created_successfully';
import LABEL_DUPLICATE_CONTACTS_FOUND from '@salesforce/label/c.Duplicate_contacts_found';

const labels = {
    title: LABEL_TITLE,
    confirm: LABEL_CONFIRM,
    cancel: LABEL_CANCEL,
    close: LABEL_CLOSE,
    activateUser: LABEL_ACTIVATE_USER,
    name: LABEL_NAME,
    email: LABEL_EMAIL,
    error: LABEL_ERROR,
    success: LABEL_SUCCESS,
    userCreated: LABEL_USER_CREATED,
    duplicateContactsFound: LABEL_DUPLICATE_CONTACTS_FOUND
};

export default class PlacementActivateUser extends NavigationMixin(LightningElement) {
    @api recordId;
    @track
    _isModalOpen = false;
    
    get isModalOpen() {
        return this._isModalOpen;
    }
    
    set isModalOpen(value) {
        if (value === false) {
            this.showConfirmationScreen = true;
            this.showDuplicateSelection = false;
            this.noContactSelected = true;
            this.hasDuplicates = false;
            this.duplicateContacts = [];
        }
        this._isModalOpen = value;
    }

    labels = labels;
    showConfirmationScreen = true;
    showDuplicateSelection = false;
    noContactSelected = true;

    candidateId;
    vendorId;
    hasDuplicates;
    duplicateContacts = [];
    licensesAvailable;
    noLicensesAvailable;
    isVendor = false;
    noEmail = false;
    loaded = false;
    hasDuplicates = false;
    isLoading = true;
    @track errorMessage = 'Cannot create user, no licenses available.';
    wiredCandidateCreationSummary;

    vendorFields = [
        VENDOR_NAME_FIELD,
        VENDOR_TYPE_FIELD
    ];

    candidateFields = [
        CANDIDATE_EMAIL_FIELD,
        CANDIDATE_FIRST_NAME_FIELD,
        CANDIDATE_PREFIX_FIELD,
        CANDIDATE_LAST_NAME_FIELD
    ];

    successEvent = new ShowToastEvent({
        title: labels.success,
        message: labels.userCreated,
        variant: 'success',
        mode: 'dismissable'
    });

    @wire(getCandidateCreationSummary, { placementId: '$recordId' })
    wiredCandidateCreationSummary(result) {
        this.wiredCandidateCreationSummary = result;
        const { error, data } = result;
        if (data) {
            this.candidateId = data.candidateId;
            this.vendorId = data.vendorId;
            this.hasErrors = !data.isValid;
            this.errors = data.errors;
            this.loaded = true;
        } else if (error) {
            this.errorMessage = error.body.message;
            this.loaded = true;
        }
        this.isLoading = false;
    }

    async handleClick() {
        this.loaded = false;
        await refreshApex(this.wiredCandidateCreationSummary);
        this.loaded = true;
        this.isModalOpen = true;
    }

    handleConfirm() {
        this.isLoading = true;
        createProfessionalUserFromCandidate({ candidateId: this.candidateId })
        .then((result) => {
            console.log('result', JSON.stringify(result));
            if (result.isSuccess) {
                this.dispatchEvent(this.successEvent);
                this.isModalOpen = false;
            } else if (result.hasDuplicates) {
                this.showConfirmationScreen = false;
                this.showDuplicateSelection = true;
                this.hasDuplicates = true;
                this.duplicateContacts = result.duplicateContacts.map(contact => {
                    const contactData = {
                        Id: contact.Id,
                        Name: contact.Name,
                        Email: contact.Email
                    };
                    
                    this[NavigationMixin.GenerateUrl]({
                        type: 'standard__recordPage',
                        attributes: {
                            recordId: contact.Id,
                            actionName: 'view',
                        },
                    }).then((url) => {
                        contactData.url = url;
                    });

                    return contactData;
                });
            } else {
                this.dispatchEvent(this.getErrorEvent(result.errorMessage));
            }
        })
        .catch(error => {
            const errorBody = JSON.parse(JSON.stringify(error));
            const message = errorBody.message;
            console.error(message);
            console.error(errorBody.stack);

            this.dispatchEvent(this.getErrorEvent(message));
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    handleConfirmContactSelection() {
        this.isLoading = true;
        createProfessionalUserFromContact({ candidateId: this.candidateId, contactId: this.selectedContactId })
        .then(() => {
            this.dispatchEvent(this.successEvent);
            this.isModalOpen = false;
        })
        .catch(error => {
            const errorBody = JSON.parse(JSON.stringify(error));
            const message = errorBody.message;
            console.error(message);
            console.error(errorBody.stack);

            this.dispatchEvent(this.getErrorEvent(message));
        })
        .finally(() => {
            this.showConfirmationScreen = true;
            this.showDuplicateSelection = false;
            this.isModalOpen = false;
            this.isLoading = false;
        });
    }

    handleCancel() {
        this.isModalOpen = false;
    }

    handleContactSelection(event) {
        this.selectedContactId = event.target.value;
        this.noContactSelected = false;
    }

    getErrorEvent(errorMessage) {
        return new ShowToastEvent({
            title: labels.error,
            message: errorMessage,
            variant: 'error',
            mode: 'dismissable'
        });
    }
}
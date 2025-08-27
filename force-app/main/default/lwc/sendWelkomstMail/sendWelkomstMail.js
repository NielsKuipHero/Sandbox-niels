import { LightningElement, wire, api, track } from 'lwc';
import getData from '@salesforce/apex/SendWelkomstMailController.returnString';
import sendEmail from '@salesforce/apex/SendWelkomstMailController.sendEmail';
import deleteFile from '@salesforce/apex/SendWelkomstMailController.deleteFile';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';
import Id from '@salesforce/user/Id';
import { refreshApex } from '@salesforce/apex';



export default class SendWelkomstMail extends LightningElement {

    handleCloseClick() {
        console.log('Close button clicked');
        this.showCard = false; // Set showCard to false to hide the card
    }
    
    @api recordId; 
    dataWrapper;

    email;
    otherRelevantDetails;
    subject;
    body;
    ccAddresses;
    bccAddresses;
    bodyChanged = false;
    @track standardDocumentsAttachment;
    loading = false;
    isError = false;
    errorMessage;

    @track documentAttachmentIds = [];
    @track extraDocumentsAttachment = [];

    appliedFormats = {
        font: 'sans-serif',
        size: 10
    };
    
    channelName = '/event/PlacementUpdateEvent__e';
    subscription = {};

    @wire(getData, {placementId: '$recordId', userId: Id, type: 'Welkomst'})
    wiredUser(result) {
        this.refreshView = result;
        refreshApex(this.refreshView);
        if (result.data) {
            this.dataWrapper = result.data;
            this.isError = this.dataWrapper.isError;
            this.errorMessage = this.dataWrapper.errorMessage;
            this.body = this.dataWrapper.body;
            this.email = this.dataWrapper.email; 
            this.subject = this.dataWrapper.subject;
            this.ccAddresses = this.dataWrapper.ccToAddresses;
            this.bccAddresses = this.dataWrapper.bccToAddresses;
            this.otherRelevantDetails = this.dataWrapper.otherRelevantDetails;
            this.standardDocumentsAttachment = this.dataWrapper.attachments;
            const editor = this.template.querySelector('lightning-input-rich-text');
            editor.setFormat(this.appliedFormats);
        } 
        
        else if (result.error) {
            console.log(result.error);
        }
    }

    handleUploadAttachmentFinished(event) {
        const uploadedFiles = event.detail.files;
        uploadedFiles.forEach(element => {
            this.extraDocumentsAttachment.push(element);
            this.documentAttachmentIds.push(element.documentId)  
        });
    }

    handleDeleteStandardFileAttachment(event){
        var fileId = event.currentTarget.id.substring(0,18);
        var indexToDelete = 0;
        this.standardDocumentsAttachment.forEach((element, index) => {
            if(element.Id == fileId){
                indexToDelete = index;
            }
        })

        var newStandardDocumentsAttachment = [...this.standardDocumentsAttachment];
        newStandardDocumentsAttachment.splice(indexToDelete, 1);
        this.standardDocumentsAttachment = newStandardDocumentsAttachment;
    }

    handleDeleteFileAttachment(event){
        var fileId = event.currentTarget.id.substring(0,18);
        var indexToDelete = 0;
        this.extraDocumentsAttachment.forEach((element, index) => {
            if(element.documentId == fileId){
                indexToDelete = index;
            }
        })
        this.extraDocumentsAttachment.splice(indexToDelete, 1);
        this.documentAttachmentIds.splice(indexToDelete, 1);

        deleteFile({documentId: fileId})
        .then(result =>{
           
        })
    }

    send(){
        this.loading = true;
        sendEmail({body: this.body, bodyChanged: this.bodyChanged, placementId: this.recordId, type: 'Welkomst',  subject: this.subject, extraDocumentIds: this.documentAttachmentIds, standardDocuments :this.standardDocumentsAttachment, ccAddresses: this.ccAddresses, bccAddresses: this.bccAddresses})
        .then(result => {
                this.dispatchEvent(new CloseActionScreenEvent());
                getRecordNotifyChange([{recordId: this.recordId}]);
                this.loading = false;
        })
    }

    handleEmailChange(event){
        this.email = event.detail.value;
    }
    handleOnderwerpChange(event){
        this.subject = event.detail.value;
    }
    handleBodyChange(event){
        this.body = event.detail.value;
        this.bodyChanged = true;
        console.log(this.body);
    }
}
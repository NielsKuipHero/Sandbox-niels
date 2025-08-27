import { LightningElement, track, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getSearchResults from '@salesforce/apex/InteresseOverzichtContactController.getSearchResults';
import getCurrentInteresse from '@salesforce/apex/InteresseOverzichtContactController.getCurrentInteresse';
import createInteresse from '@salesforce/apex/InteresseOverzichtContactController.addInteresse';
import deleteInteresse from '@salesforce/apex/InteresseOverzichtContactController.deleteInteresse';
import createNieuwInteresse from '@salesforce/apex/InteresseOverzichtContactController.createNieuwInteresse';
import noInteresse from '@salesforce/apex/InteresseOverzichtContactController.noInteresse';
import noSalesContact from '@salesforce/apex/InteresseOverzichtContactController.noSalesContact';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';
import Id from '@salesforce/user/Id';

export default class interesseOverzichtContact extends LightningElement {
    searchTerm = '';
    @track currentInteresses;
    @track noInterest;
    @track foundItems;
    @track showNew = false;
    @track showNoInterest = true;
    @track showIsSalesContact = true;
    @track noSalesContact;
    @api recordId;
    expand = false;
    loading = false;
    hasInteresses;

    @wire(getCurrentInteresse, {contactId: '$recordId'})
        wiredInteresses(result) {
            this.refreshView = result;
            if (result.data) {
                this.hasInteresses = result.data.hasInteresses;
                this.currentInteresses = result.data.interesses;
                this.noInterest = result.data.heeftGeenInteresse;
                this.noSalesContact = result.data.isGeenSalesContact;
                if(this.hasInteresses){
                    this.showNoInterest = false;
                    this.showIsSalesContact = false;
                }else{
                    this.showNoInterest = !this.noInterest;
                    this.showIsSalesContact = !this.noSalesContact;
                }
            } else if (result.error) {

        }
    }

    handleLookupSearch(event){
        this.searchTerm = event.detail.value;  
        getSearchResults({searchTerm: this.searchTerm, currentInteresseList: JSON.stringify(this.currentInteresses)})
            .then(result => {
                this.foundItems = result;
                if(this.foundItems.length > 0){
                    this.showNew = false;
                }else{
                    
                    this.showNew = true;
                }
                if(this.searchTerm.length == 0){
                    if(!this.noInterest){
                        this.showNoInterest = true;
                    }
                    this.showNew = false;
                }else{
                    this.showNoInterest = false;
                }
            })
            .catch(error => {
                console.log (error);
            });
    }

    handleNieuwInteresse(event){
        this.loading = true;
        createNieuwInteresse({contactId: this.recordId, searchTerm: this.searchTerm, userId : Id})
        .then(result => {
            this.loading = false;
            this.foundItems = null;
            this.searchTerm = '';
            this.hasInteresses = result.hasInteresses;
            this.currentInteresses = result.interesses;
            this.showNew = false;
            refreshApex(this.refreshView);
            getRecordNotifyChange([{recordId: this.recordId}]);
        })
        .catch(error => {
            this.loading = false;
            console.log (error);
        });
    }

    handleAddInteresse(event){
        this.loading = true;
        var interesseIdTarget = event.currentTarget.id.substring(0,18)
        createInteresse({contactId: this.recordId, interesseId : interesseIdTarget, userId : Id})
        .then(result => {
            this.loading = false;
            this.foundItems = null;
            this.searchTerm = '';
            this.hasInteresses = result.hasInteresses;
            this.currentInteresses = result.interesses;
            this.noSalesContact = false;
            refreshApex(this.refreshView);
            getRecordNotifyChange([{recordId: this.recordId}]);
        })
        .catch(error => {
            this.loading = false;
            console.log (error);
        });
    }

    handleNoInteresse(event){
        this.loading = true;
        noInteresse({contactId: this.recordId})
        .then(result => {
            this.loading = false;
            this.searchTerm = '';
            this.showNoInterest = false;
            this.noInterest = true;
            refreshApex(this.refreshView);
            getRecordNotifyChange([{recordId: this.recordId}]);
        })
        .catch(error => {
            this.loading = false;
            console.log (error);
        });
    }

    handleNoSalesContact(event){
        this.loading = true;
        noSalesContact({contactId: this.recordId})
        .then(result => {
            this.loading = false;
            this.searchTerm = '';
            this.showIsSalesContact = false;
            this.noSalesContact = true;
            this.showNoInterest = false;
            this.noInterest = true;
            refreshApex(this.refreshView);
            getRecordNotifyChange([{recordId: this.recordId}]);
        })
        .catch(error => {
            this.loading = false;
            console.log (error);
        });
    }

    handleDeleteInteresse(event){
        this.loading = true;
        var interesseIdTarget = event.currentTarget.id.substring(0,18);
        deleteInteresse({accountInteresseId: interesseIdTarget})
        .then(result => {
            this.loading = false;
            this.searchTerm = '';
            refreshApex(this.refreshView);
            getRecordNotifyChange([{recordId: this.recordId}]);
        })
        .catch(error => {
            this.loading = false;
            console.log (error);
        });
    }
}
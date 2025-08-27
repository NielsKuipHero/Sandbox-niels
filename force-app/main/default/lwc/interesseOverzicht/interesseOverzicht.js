import { LightningElement, track, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getSearchResults from '@salesforce/apex/InteresseOverzichtController.getSearchResults';
import getCurrentInteresse from '@salesforce/apex/InteresseOverzichtController.getCurrentInteresse';
import createInteresse from '@salesforce/apex/InteresseOverzichtController.addInteresse';
import deleteInteresse from '@salesforce/apex/InteresseOverzichtController.deleteInteresse';

export default class interesseOverzicht extends LightningElement {
    searchTerm = '';
    @track currentInteresses;
    @track foundItems;
    @api recordId;
    expand = false;
    loading = false;
    hasInteresses;

    @wire(getCurrentInteresse, {accountId: '$recordId'})
        wiredInteresses(result) {
            this.refreshView = result;
            if (result.data) {
                this.hasInteresses = result.data.hasInteresses;
                this.currentInteresses = result.data.interesses;
            } else if (result.error) {

        }
    }

    handleLookupSearch(event){
        this.searchTerm = event.detail.value;        
        getSearchResults({searchTerm: this.searchTerm, currentInteresseList: JSON.stringify(this.currentInteresses)})
            .then(result => {
               this.foundItems = result;
               console.log(this.foundItems);
            })
            .catch(error => {
                console.log (error);
            });
    }

    handleAddInteresse(event){
        this.loading = true;
        var interesseIdTarget = event.currentTarget.id.substring(0,18)
        createInteresse({accountId: this.recordId, interesseId : interesseIdTarget})
        .then(result => {
            this.loading = false;
            this.foundItems = null;
            this.searchTerm = '';
            this.hasInteresses = result.hasInteresses;
            this.currentInteresses = result.interesses;
            refreshApex(this.refreshView);
        })
        .catch(error => {
            this.loading = false;
            console.log (error);
        });
    }

    handleDeleteInteresse(event){
        this.loading = true;
        var interesseIdTarget = event.currentTarget.id.substring(0,18);
        console.log(interesseIdTarget);
        deleteInteresse({accountInteresseId: interesseIdTarget})
        .then(result => {
            this.loading = false;
            this.searchTerm = '';
            refreshApex(this.refreshView);
        })
        .catch(error => {
            this.loading = false;
            console.log (error);
        });
    }
}
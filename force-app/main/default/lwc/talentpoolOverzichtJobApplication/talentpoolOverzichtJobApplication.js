import { LightningElement, track, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getSearchResults from '@salesforce/apex/TalentpoolOverzichtJAController.getSearchResults';
import getCurrentTalentpool from '@salesforce/apex/TalentpoolOverzichtJAController.getCurrentTalentpools';
import createTalentpool from '@salesforce/apex/TalentpoolOverzichtJAController.addTalentpool';
import deleteTalentpool from '@salesforce/apex/TalentpoolOverzichtJAController.deleteTalentpool';

export default class TalentpoolOverzichtJobApplication extends LightningElement {

    searchTerm = '';
    @track currentTalentpools;
    @track foundItems;
    @api recordId;
    expand = false;
    loading = false;
    hasTalentpools;

    @wire(getCurrentTalentpool, {jobApplicationId: '$recordId'})
        wiredTalentpools(result) {
            this.refreshView = result;
            if (result.data) {
                this.hasTalentpools = result.data.hasTalentpools;
                this.currentTalentpools = result.data.talentpools;
            } else if (result.error) {

        }
    }

    handleLookupSearch(event){
        this.searchTerm = event.detail.value;        
        getSearchResults({searchTerm: this.searchTerm, currentTalentpoolList: JSON.stringify(this.currentTalentpools)})
            .then(result => {
               this.foundItems = result;
            })
            .catch(error => {
                console.log (error);
            });
    }

    handleAddTalentpool(event){
        this.loading = true;
        var talentpoolsIdTarget = event.currentTarget.id.substring(0,18)
        createTalentpool({jobApplicationId: this.recordId, talentpoolId : talentpoolsIdTarget})
        .then(result => {
            this.loading = false;
            this.foundItems = null;
            this.searchTerm = '';
            this.hasTalentpools = result.hasTalentpools;
            this.currentTalentpools = result.talentpools;
            refreshApex(this.refreshView);
        })
        .catch(error => {
            this.loading = false;
            console.log (error);
        });
    }

    handleDeleteTalentpool(event){
        this.loading = true;
        var talentpoolsIdTarget = event.currentTarget.id.substring(0,18);
        deleteTalentpool({personInTalentpoolId: talentpoolsIdTarget})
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
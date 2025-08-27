import { LightningElement, wire, api } from 'lwc';
import getActivities from '@salesforce/apex/CandidateOverviewController.getTimeLineItems';

export default class CandidateOverview extends LightningElement {
    @api recordId; 
    @api Objectname;
    activities;
    kandidaatStatus;

    @wire(getActivities, {id: '$recordId'})
    wiredUser(result) {
        if (result.data) {
            console.log(result.data);
            this.activities = result.data.items; 
            this.kandidaatStatus = result.data.kandidaatStatus;
        } else if (result.error) {
            console.log(result.error);
        }
    }

    handleOpen(event){
        var id = 'A' + event.currentTarget.id.slice(0, event.currentTarget.id.lastIndexOf("-"));
        var item = this.template.querySelector("article[data-id='" + id + "']");
        if(event.target.iconName == 'utility:chevrondown'){
            event.target.iconName='utility:chevronright';
        }else{
            event.target.iconName='utility:chevrondown';
        }
        item.classList.toggle('showArticle');
    }
}
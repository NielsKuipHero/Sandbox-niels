import { LightningElement, api, track } from 'lwc';
// import { cardOpen } from 'c/includeCard';
import getIconName from '@salesforce/apex/LWCUtils.getIconName';

export default class InclCardHeader extends LightningElement {
	@api title;
	@api objectApiName;
	@api fallbackIcon;
	@track iconName;

	connectedCallback() {
		getIconName({'sobjectApiName': this.objectApiName })
		.then(response => {
			this.iconName = response;
		})
		.catch(error => {
			console.log(error);
		});
	}

	renderedCallback() {
		if(this.iconName === undefined || this.iconName === null) {
			this.iconName = this.fallbackIcon;
		}
	}
}
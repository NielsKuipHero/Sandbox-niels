import { LightningElement, api, track } from 'lwc';
import getIconName from '@salesforce/apex/LWCUtils.getIconName';
import { loadStyle } from 'lightning/platformResourceLoader';
import styles from '@salesforce/resourceUrl/DossierItemStyling';

export default class InclCardHeaderWithToggle extends LightningElement {
	@api title;
	@api objectApiName;
	@api buttonTrueText;
	@api buttonTrueLabel;
	@api buttonTrueMsg;
	@api buttonFalseText;
	@api buttonFalseLabel;
	@api buttonFalseMsg;
	@api buttonState = false;
	@track iconName;
	@api fallbackIcon;
	toggleLabel;
	buttonLabel;
	constructor() {
		super();
		
		Promise.all([
			loadStyle(this, styles)
		]);
	}

	connectedCallback() {
		getIconName({'sobjectApiName': this.objectApiName })
		.then(response => {
			this.iconName = response;
		})
		.catch(error => {
			this.iconName = this.fallbackIcon;
			console.error(error);
		});
	}
	
	renderedCallback() {
		this.changeButtonLabel();
	}

	handleButtonClick(e) {
		this.buttonState = !this.buttonState;

		if(this.buttonState === true) {
			this.dispatchEvent(new CustomEvent(this.buttonTrueMsg));
		} else {
			this.dispatchEvent(new CustomEvent(this.buttonFalseMsg));
		}
	}

	changeButtonLabel() {
		this.buttonLabel = this.buttonState ? this.buttonTrueLabel : this.buttonFalseLabel;
	}
}
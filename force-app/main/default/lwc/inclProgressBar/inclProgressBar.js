import { LightningElement, api, track } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';

export default class InclProgressBar extends LightningElement {
	@api current = 0;
	@api total = 0;
	@api variant;
	@track variantClass = '';
	@track loading = true;
	@track complete = false;

	renderedCallback() {
		this.complete = this.current === this.total ? true : false;
		
		if(this.variant !== undefined && this.variant !== null) {
			if(this.variant === 'card-title-gray') {
				this.variantClass = 'slds-page-header slds-page-header_joined slds-shrink-none slds-is-relative';
			}
		}
		
		this.loading = false;
	}

	get progressbarClass() {
		return `slds-progress-bar__value ${this.complete ? 'slds-progress-bar__value_success' : ''}`;
	}

	get progressbarPercentage() {
		return `width: ${((this.current / this.total) * 100).toFixed(2)}%`;
	}
}
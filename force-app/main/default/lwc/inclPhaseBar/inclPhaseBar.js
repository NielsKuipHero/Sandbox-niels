// Example input:
// let settings = [
// 	{
// 		label: 'Voor contracts',
// 		current: 4,
// 		total: 4,
// 	},
// 	{
// 		label: 'Voor facturatie',
// 		current: 5,
// 		total: 9,
// 	},
// 	{
// 		label: 'Overig',
// 		current: 1,
// 		total: 3
// 	}
// ];

import { LightningElement, api, track } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import globalStyles from '@salesforce/resourceUrl/globalStyles';

export default class InclPhaseBar extends LightningElement {
	@api variant;
	@track phases = [];
	variantClass = '';
	complete = false;
	valid = false;
	phaseBarClass;

	_settings;
    @api get settings() {
        return this._settings;
    }
    set settings(val) {
		try {
			const parsedVal = val;

			if(parsedVal) {
				this.valid = this.validateInput(parsedVal);

				if(this.valid === true) {
					const totalItems = parsedVal.reduce((sum, p) => sum + p.total, 0);
					this.phaseBarClass = totalItems === 0 ? 'phase-bar stretch-items' : 'phase-bar';

					this.phases = parsedVal.map(p => {
						const isComplete = p.current === p.total;
						const progression = isComplete ? 100 : ((p.current / p.total) * 100).toFixed(2);
						let width = 0;

						if (totalItems === 0) {
							width = (100 / parsedVal.length).toFixed(2);
						} else {
							width = ((p.total / totalItems) * 100).toFixed(2);
						}

						return {
							...p,
							complete: isComplete,
							width: `width: ${width}%`,
							progression: `width: ${progression}%`,
							classList: `phase-background${isComplete ? ' phase-background-success' : ''}`
						};
					});
					
					// console.info('this.phases in includePhaseBar.js', JSON.stringify(this.phases, null, 2));
				} else {
					console.error('Phasebar input is invalid, please check your data');
				}
			}
		} catch (e) {
			console.error(e);
		}
    }

	connectedCallback() {
        loadStyle(this, globalStyles)
            .catch(error => {
                console.error('Error loading styles:', error);
            });
    }

	renderedCallback() {
		if(this.variant !== undefined
		&& this.variant !== null
		&& this.phases.length > 0) {
			if(this.variant === 'card-title-gray') {
				this.variantClass = 'slds-page-header slds-page-header_joined slds-shrink-none slds-is-relative';
			}
		}

		// this.complete = this.current === this.total ? true : false;
	}

	validateInput(input) {
		let validity = true;

		input.every((v) => {
			if(typeof v.label !== 'string') {
				validity = false;
				return false;
			}

			if(typeof v.current !== 'number') {
				validity = false;
				return false;
			}

			if(typeof v.total !== 'number') {
				validity = false;
				return false;
			}
		});

		return validity;
	}
}
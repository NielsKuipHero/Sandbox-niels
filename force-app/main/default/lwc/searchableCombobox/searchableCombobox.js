import { LightningElement, api, track } from 'lwc';

import searchEllipsisLabel from '@salesforce/label/c.Search_ellipsis';
import completeThisFieldLabel from '@salesforce/label/c.Complete_this_field';

const labels = {
	searchEllipsis: searchEllipsisLabel,
	completeThisField: completeThisFieldLabel
}

export default class SearchableCombobox extends LightningElement {
	@api label = labels.searchEllipsis;
	@api placeholder = labels.searchEllipsis;
	@api required = false;
	@api disabled = false;
	@api variant = 'standard'; // standard, label-hidden, label-inline, label-stacked
	@api messageWhenValueMissing = labels.completeThisField;
	@api chooseFirstAsDefault = false;
	
	@track searchResults;
	selectedOption;
	_preventCloseOnNextClick = false;
	
	_options;
	isListening = false;
	
	labels = labels;
	
	@api 
	get options() {
		return this._options || [];
	}
	set options(value) {
		this._options = value;
		// Reset search results when options change
		this.searchResults = null;
		
		// Select first option by default if chooseFirstAsDefault is true and options exist
		if (this.chooseFirstAsDefault && value && value.length > 0 && !this.selectedOption) {
			this.selectedOption = value[0];
			// Dispatch change event for the default selection
			this.dispatchChangeEvent(this.selectedOption.value);
		}
	}
	
	@api
	get value() {
		return this.selectedOption ? this.selectedOption.value : null;
	}
	set value(value) {
		if (value && this._options) {
			this.selectedOption = this._options.find(option => option.value === value) || null;
		} else {
			this.selectedOption = null;
		}
	}
	
	renderedCallback() {
		if (this.isListening) return;
		
		window.addEventListener("click", this.handleWindowClick.bind(this));
		this.isListening = true;
	}
	
	disconnectedCallback() {
		window.removeEventListener("click", this.handleWindowClick.bind(this));
		this.isListening = false;
	}
	
	/**
	 * This function compares the name of the component with the name of the clicked element.
	 * If the clicked element is outside the component, the dropdown is hidden.
	 */
	handleWindowClick(event) {
		// If we need to prevent close on this click, skip and reset the flag
		if (this._preventCloseOnNextClick) {
			this._preventCloseOnNextClick = false;
			return;
		}
		
		const isInside = this.template.contains(event.target);
		
		if (this.searchResults && !isInside) {
			this.clearSearchResults();
		}
		
		// If input is empty and user clicked outside, reset to default if needed
		if (!isInside && !this.selectedOption) {
			if (this.chooseFirstAsDefault && this._options && this._options.length > 0) {
				// Reset to first option
				this.selectedOption = this._options[0];
				this.dispatchChangeEvent(this.selectedOption.value);
			} else if (this._lastSelectedOption) {
				// If there was a previous selection but no default behavior, dispatch null
				this.dispatchChangeEvent(null);
				this._lastSelectedOption = null;
			}
			// Add this line to reset the validation state after resetting
			setTimeout(() => this.reportValidity(), 0);
		}
	}
	
	search(event) {
		event.stopPropagation(); // Prevent event from bubbling up
		
		const input = event.detail.value.toLowerCase();
		if (input === '') {
			// Don't immediately clear selection, store it for potential reset
			this._lastSelectedOption = this.selectedOption;
			this.selectedOption = null;
			// Don't dispatch change event yet - will do on blur if needed
		}
		
		const result = this._options.filter((option) =>
			option.label.toLowerCase().includes(input)
		);
		this.searchResults = result;
	}
	
	selectSearchResult(event) {
		event.stopPropagation(); // Prevent event from bubbling up
		
		const selectedValue = event.currentTarget.dataset.value;
		
		this.selectedOption = this._options.find(
			(option) => option.value === selectedValue
		);
		
		// First clear search results
		this.clearSearchResults();
		
		// Then dispatch the change event
		if (this.selectedOption) {
			this.dispatchChangeEvent(this.selectedOption.value);
		} else {
			this.dispatchChangeEvent(null);
		}
		
		// Use a slightly longer timeout to ensure the UI has updated
		// and the input value is properly set before validation
		setTimeout(() => {
			const input = this.template.querySelector('lightning-input');
			if (input) {
				// Force the input to update its value before validation
				input.value = this.selectedOptionLabel;
				this.reportValidity();
			}
		}, 10);
	}
	
	clearSearchResults() {
		this.searchResults = null;
	}
	
	showPickListOptions(event) {
		// Prevent event from bubbling up
		event.stopPropagation();
		
		// Set flag to prevent the dropdown from closing on this click
		this._preventCloseOnNextClick = true;
		
		// Show all options
		this.searchResults = this._options;
	}
	
	dispatchChangeEvent(value) {
		const changeEvent = new CustomEvent('change', {
			detail: {
				value: value
			}
		});
		this.dispatchEvent(changeEvent);
	}
	
	@api
	checkValidity() {
		if (this.required && !this.value) {
			const input = this.template.querySelector('lightning-input');
			if (input) {
				input.setCustomValidity(this.messageWhenValueMissing);
			}
			return false;
		}
		
		const input = this.template.querySelector('lightning-input');
		if (input) {
			input.setCustomValidity(''); // Clear any custom error message
		}
		return true;
	}
	
	@api
	reportValidity() {
		this.checkValidity();
		const input = this.template.querySelector('lightning-input');
		return input ? input.reportValidity() : true;
	}
	
	@api
	setCustomValidity(message) {
		const input = this.template.querySelector('lightning-input');
		if (input) {
			input.setCustomValidity(message);
		}
	}
	
	get selectedOptionLabel() {
		return this.selectedOption ? this.selectedOption.label : '';
	}
}
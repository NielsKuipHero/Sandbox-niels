import { LightningElement, api, track } from 'lwc';

export default class TimeInput extends LightningElement {
	// Public API properties
	@api label = 'Time';
	@api variant = 'standard';
	@api required = false;
	@api disabled = false;
	@api placeholder = 'hh:mm';
	
	// Private tracked properties
	@track _hours = '0';
	@track _minutes = '0';
	@track hasError = false;
	@track errorMessage = '';
	@track isFirstInput = true;

	// Computed properties
	get effectivePlaceholder() {
		// Don't show placeholder when disabled (greyed out)
		if (this.disabled) {
			return '';
		}
		// Show format hint for editable fields
		return this.placeholder || 'hh:mm';
	}

	get showLabel() {
		return this.variant !== 'label-hidden';
	}
	
	get displayValue() {
		if (this.isEmpty()) {
			return '';
		}
		
		return `${this.getFormattedHours()}:${this.getFormattedMinutes()}`;
	}
	
	// Public API methods
	@api
	get value() {
		return `${this.getFormattedHours()}:${this.getFormattedMinutes()}`;
	}
	
	set value(val) {
		if (!val) {
			this.resetValues();
			return;
		}
		
		// Check if val is a number (minutes) and convert it to HH:MM format
		if (typeof val === 'number') {
			const hours = Math.floor(val / 60);
			const minutes = val % 60;
			this.setHours(hours.toString());
			this.setMinutes(minutes.toString());
			return;
		}
		
		// Handle string format (HH:MM)
		if (typeof val === 'string' && val.includes(':')) {
			const [hrs, mins] = val.split(':');
			this.setHours(hrs);
			this.setMinutes(mins);
			return;
		}
		
		// Handle any other string format by trying to parse it as a number
		if (typeof val === 'string') {
			const numVal = parseInt(val, 10);
			if (!isNaN(numVal)) {
				const hours = Math.floor(numVal / 60);
				const minutes = numVal % 60;
				this.setHours(hours.toString());
				this.setMinutes(minutes.toString());
				return;
			}
		}
		
		// If we get here, we couldn't parse the value, so reset
		this.resetValues();
	}
	
	@api
	get totalMinutes() {
		return (parseInt(this._hours, 10) * 60) + parseInt(this._minutes, 10);
	}
	
	@api checkValidity() {
		return this.validateInput();
	}
	
	@api reportValidity() {
		const isValid = this.validateInput();
		this.hasError = !isValid;
		return isValid;
	}
	
	// Event handlers
	handleFocus(event) {
		const input = event.target;
		
		if (!input.value) {
			input.value = '0:00';
			
			// Set cursor at the beginning to replace the first hour digit
			setTimeout(() => {
				input.setSelectionRange(0, 1);
			}, 0);
		}
		
		this.isFirstInput = false;
	}
	
	handleBlur(event) {
		this.processValue(event.target.value);
		event.target.value = this.isEmpty() ? '' : this.displayValue;
		this.validateAndDispatch();
	}
	
	handleKeyDown(event) {
		if (this.handleEnterKey(event)) return;
		if (this.handleColonKey(event)) return;
		if (this.handleBackspaceKey(event)) return;
		if (this.handleDigitKey(event)) return;
		this.handleSelectionReplacement(event);
	}
	
	handleInput(event) {
		const input = event.target;
		const cursorPosition = input.selectionStart;
		const oldValue = input.value;
		
		const { formattedValue, newCursorPosition } = this.formatInputValue(oldValue, cursorPosition);
		
		if (formattedValue !== oldValue) {
			input.value = formattedValue;
			
			setTimeout(() => {
				input.setSelectionRange(newCursorPosition, newCursorPosition);
			}, 0);
		}
	}
	
	// Key handling methods
	handleEnterKey(event) {
		if (event.key !== 'Enter') return false;
		
		event.preventDefault();
		this.processValue(event.target.value);
		event.target.value = this.isEmpty() ? '' : this.displayValue;
		this.validateAndDispatch();
		event.target.blur();
		return true;
	}
	
	handleColonKey(event) {
		if (event.key !== ':') return false;
		
		const input = event.target;
		if (input.value.includes(':')) {
			event.preventDefault();
			setTimeout(() => {
				input.setSelectionRange(input.value.indexOf(':') + 1, input.value.indexOf(':') + 1);
			}, 0);
			return true;
		}
		
		return false;
	}
	
	handleBackspaceKey(event) {
		if (event.key !== 'Backspace') return false;
		
		const input = event.target;
		const cursorPosition = input.selectionStart;
		const colonIndex = input.value.indexOf(':');
		
		// If cursor is right after the colon and there are no minutes
		if (cursorPosition === colonIndex + 1 && (colonIndex === input.value.length - 1 || input.value.substring(colonIndex + 1).trim() === '')) {
			// If there are hours to delete
			if (colonIndex > 0) {
				event.preventDefault();
				// Delete the last hour digit
				const newValue = input.value.substring(0, colonIndex - 1) + ':';
				input.value = newValue;
				
				// Position cursor at the new colon position
				setTimeout(() => {
					input.setSelectionRange(newValue.indexOf(':'), newValue.indexOf(':'));
				}, 0);
				return true;
			}
		}
		
		return false;
	}
	
	handleDigitKey(event) {
		if (!/^\d$/.test(event.key)) return false;
		
		const input = event.target;
		const cursorPosition = input.selectionStart;
		const colonIndex = input.value.indexOf(':');
		const isInHoursSection = cursorPosition <= colonIndex;
		
		if (isInHoursSection) {
			const hours = input.value.substring(0, colonIndex);
			
			// If typing the first digit of hours and it's > 2, move to minutes after typing
			if (cursorPosition === 0) {
				if (parseInt(event.key, 10) > 2) {
					// Let the digit be typed, but then move cursor to minutes
					setTimeout(() => {
						const newColonIndex = input.value.indexOf(':');
						input.setSelectionRange(newColonIndex + 1, newColonIndex + 1);
					}, 0);
					return false;
				}
			}
			
			// If typing the second digit of hours, move to minutes after typing
			if (cursorPosition === 1) {
				// Let the digit be typed, but then move cursor to minutes
				setTimeout(() => {
					const newColonIndex = input.value.indexOf(':');
					input.setSelectionRange(newColonIndex + 1, newColonIndex + 1);
				}, 0);
				return false;
			}
			
			// Prevent typing more than 2 digits for hours
			if (hours.length >= 2 && cursorPosition >= hours.length) {
				event.preventDefault();
				return true;
			}
		} else {
			const minutes = input.value.substring(colonIndex + 1);
			if (minutes.length >= 2 && cursorPosition >= colonIndex + 1 + minutes.length) {
				event.preventDefault();
				return true;
			}
		}
		
		return false;
	}
	
	handleSelectionReplacement(event) {
		if (!/^\d$/.test(event.key)) return false;
		
		const input = event.target;
		const selectionStart = input.selectionStart;
		const selectionEnd = input.selectionEnd;
		
		// If the entire value is selected or a significant portion
		if (selectionStart === 0 && selectionEnd >= input.value.length - 1) {
			event.preventDefault();
			// Replace with just the digit at the beginning (hours position) and add 00 for minutes
			input.value = event.key + ':00';
			
			// If digit > 2, position cursor after the colon (in minutes section)
			// Otherwise, position cursor after the hours digit (before the colon)
			setTimeout(() => {
				if (parseInt(event.key, 10) > 2) {
					input.setSelectionRange(2, 2); // After colon
				} else {
					input.setSelectionRange(1, 1); // Before colon
				}
			}, 0);
			return true;
		}
		
		return false;
	}
	
	// Formatting methods
	formatInputValue(value, cursorPosition) {
		let formattedValue = value.replace(/[^0-9:]/g, '');
		let newCursorPosition = cursorPosition - (value.substring(0, cursorPosition).length - formattedValue.substring(0, cursorPosition).length);
		
		// Ensure there's a colon
		if (!formattedValue.includes(':')) {
			formattedValue = ':';
			newCursorPosition = Math.min(newCursorPosition, 0);
		}
		
		// Ensure there's only one colon
		const colonCount = (formattedValue.match(/:/g) || []).length;
		if (colonCount > 1) {
			const firstColonIndex = formattedValue.indexOf(':');
			formattedValue = formattedValue.substring(0, firstColonIndex + 1) + formattedValue.substring(firstColonIndex + 1).replace(/:/g, '');
			
			if (cursorPosition > firstColonIndex) {
				newCursorPosition -= (colonCount - 1);
			}
		}
		
		// Split into hours and minutes
		const colonIndex = formattedValue.indexOf(':');
		let hours = formattedValue.substring(0, colonIndex);
		let minutes = formattedValue.substring(colonIndex + 1);
		
		// Limit hours to 2 digits
		if (hours.length > 2) {
			hours = hours.substring(0, 2);
			if (newCursorPosition <= colonIndex && newCursorPosition > 2) {
				newCursorPosition = 2;
			}
		}
		
		// Limit minutes to 2 digits
		if (minutes.length > 2) {
			minutes = minutes.substring(0, 2);
			if (newCursorPosition > colonIndex + minutes.length) {
				newCursorPosition = colonIndex + 3; // +3 for colon + 2 digits
			}
		}
		
		// Combine hours and minutes
		formattedValue = `${hours}:${minutes}`;
		
		// Ensure cursor position is within valid range
		newCursorPosition = Math.max(0, Math.min(newCursorPosition, formattedValue.length));
		
		return { formattedValue, newCursorPosition };
	}
	
	processValue(value) {
		if (!value || value.trim() === '') {
			this.resetValues();
			return;
		}
		
		if (value.includes(':')) {
			const [hours, minutes] = value.split(':');
			this.setHours(hours);
			this.setMinutes(minutes);
		} else {
			this.processNumericValue(value);
		}
		
		this.capValues();
	}
	
	processNumericValue(value) {
		const numValue = parseInt(value, 10);
		
		if (isNaN(numValue)) {
			this.resetValues();
			return;
		}
		
		if (numValue <= 23) {
			this._hours = numValue.toString();
			this._minutes = '0';
			return;
		}
		
		const valueStr = numValue.toString();
		if (valueStr.length < 3) {
			this.resetValues();
			return;
		}
		
		const hoursStr = valueStr.substring(0, valueStr.length - 2);
		const minutesStr = valueStr.substring(valueStr.length - 2);
		
		const parsedHours = parseInt(hoursStr, 10);
		const parsedMinutes = parseInt(minutesStr, 10);
		
		if (parsedHours <= 23 && parsedMinutes <= 59) {
			this.setHours(parsedHours.toString());
			this.setMinutes(parsedMinutes.toString());
		} else if (parsedHours > 23) {
			this.setHours('23');
			this.setMinutes(parsedMinutes <= 59 ? parsedMinutes.toString() : '59');
		} else {
			this.resetValues();
		}
	}
	
	// Helper methods
	resetValues() {
		this._hours = '0';
		this._minutes = '0';
	}
	
	capValues() {
		const hrs = parseInt(this._hours, 10);
		if (hrs > 23) {
			this._hours = '23';
		}
		
		const mins = parseInt(this._minutes, 10);
		if (mins > 59) {
			this._minutes = '59';
		}
	}
	
	isEmpty() {
		return parseInt(this._hours, 10) === 0 && parseInt(this._minutes, 10) === 0;
	}
	
	getFormattedHours() {
		return parseInt(this._hours, 10).toString();
	}
	
	getFormattedMinutes() {
		return parseInt(this._minutes, 10).toString().padStart(2, '0');
	}
	
	setHours(hoursStr) {
		if (!hoursStr || hoursStr.trim() === '') {
			this._hours = '0';
			return;
		}
		
		const hrs = parseInt(hoursStr, 10);
		if (isNaN(hrs)) {
			this._hours = '0';
			return;
		}
		
		this._hours = hrs >= 0 ? hrs.toString() : '0';
	}
	
	setMinutes(minutesStr) {
		if (!minutesStr || minutesStr.trim() === '') {
			this._minutes = '0';
			return;
		}
		
		const mins = parseInt(minutesStr, 10);
		if (isNaN(mins)) {
			this._minutes = '0';
			return;
		}
		
		this._minutes = mins >= 0 ? mins.toString() : '0';
	}
	
	validateInput() {
		this.hasError = false;
		
		const hrs = parseInt(this._hours, 10);
		const mins = parseInt(this._minutes, 10);
		
		if (isNaN(hrs) || isNaN(mins)) {
			this.setError('Please enter valid numbers');
			return false;
		}
		
		if (hrs < 0 || hrs > 23) {
			this.setError('Hours must be between 0 and 23');
			return false;
		}
		
		if (mins < 0 || mins > 59) {
			this.setError('Minutes must be between 0 and 59');
			return false;
		}
		
		return true;
	}
	
	setError(message) {
		this.hasError = true;
		this.errorMessage = message;
	}
	
	validateAndDispatch() {
		this.capValues();
		
		if (this.validateInput()) {
			this.dispatchEvent(new CustomEvent('change', {
				detail: {
					value: this.totalMinutes
				}
			}));
		}
	}
	
	handleOpenEditModal() {
		// Dispatch an event to the parent component to open the edit modal
		const openModalEvent = new CustomEvent('openeditmodal', {
			detail: {
				value: this.value,
				totalMinutes: this.totalMinutes
			},
			bubbles: true,
			composed: true
		});
		this.dispatchEvent(openModalEvent);
	}
}
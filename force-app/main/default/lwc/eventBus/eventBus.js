import { LightningElement } from 'lwc';

// Create a static event bus that can be imported by other components
const events = {};

export default class EventBus extends LightningElement {
	static publish(eventName, payload) {
		// console.log(`[EventBus] Publishing event: ${eventName}`, payload);
		
		if (events[eventName]) {
			// console.log(`[EventBus] Found ${events[eventName].length} subscribers for ${eventName}`);
			events[eventName].forEach(callback => {
				try {
					callback(payload);
				} catch (error) {
					console.error(`[EventBus] Error in ${eventName} event handler:`, error);
				}
			});
		} else {
			// console.log(`[EventBus] No subscribers found for ${eventName}`);
		}
	}

	static subscribe(eventName, callback) {
		// console.log(`[EventBus] New subscription to ${eventName}`);
		
		if (!events[eventName]) {
			events[eventName] = [];
			// console.log(`[EventBus] Created new event type: ${eventName}`);
		}
		
		events[eventName].push(callback);
		// console.log(`[EventBus] Now ${events[eventName].length} subscribers for ${eventName}`);
		
		// Return an unsubscribe function
		return () => {
			// console.log(`[EventBus] Unsubscribing from ${eventName}`);
			events[eventName] = events[eventName].filter(cb => cb !== callback);
			// console.log(`[EventBus] Now ${events[eventName]?.length || 0} subscribers for ${eventName}`);
		};
	}
	
	// Add a debug method to inspect current subscriptions
	static debug() {
		// console.log('[EventBus] Current event subscriptions:');
		Object.keys(events).forEach(eventName => {
			// console.log(`[EventBus] - ${eventName}: ${events[eventName].length} subscribers`);
		});
	}
}
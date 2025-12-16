///////// Iframe Resizer //////////
// Select ALL maximizable iframe containers on the page
const initIFrame = () => {
	const allIframeContainers = document.querySelectorAll('.maximizable-iframe-container');

	// Loop through each container and apply the interactive logic
	allIframeContainers.forEach(container => {
		const toggleButton = container.querySelector('.iframe-toggle-button');
		const backButton = container.querySelector('.iframe-back-button');
		const iframe = container.querySelector('iframe');
		console.log("AAA", iframe)

		// This function toggles the state for THIS specific container
		function toggleMaximize() {
			const isMaximized = container.classList.contains('maximized');

			// Toggle the class on the container that was clicked
			container.classList.toggle('maximized');

			// Update the button text based on the new state
			if (container.classList.contains('maximized')) {
				toggleButton.innerHTML = '↙ Minimize';
			} else {
				toggleButton.innerHTML = '↗ Maximize';
			}
		}

		// Add a click event listener to the button inside THIS container
		if (toggleButton) {
			toggleButton.addEventListener('click', toggleMaximize);
		}
		if (backButton) {
			backButton.addEventListener('click', () => {
			iframe.contentWindow.history.back()
		   });
		}
	});

	// Add a single, global keyboard listener to minimize with the 'Escape' key
	document.addEventListener('keydown', (event) => {
		if (event.key === 'Escape') {
			// Find the currently maximized container, if any
			const maximizedContainer = document.querySelector('.maximizable-iframe-container.maximized');

			if (maximizedContainer) {
				// If one is found, minimize it
				maximizedContainer.classList.remove('maximized');

				// And update its corresponding button text
				const toggleButton = maximizedContainer.querySelector('.iframe-toggle-button');
				if (toggleButton) {
					toggleButton.innerHTML = '↗ Maximize';
				}
			}
		}
	});
	console.log("Script loaded and ready to use.");
}

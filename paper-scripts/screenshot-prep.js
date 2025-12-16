// Create a <style> element
const styleSheet = document.createElement("style");

// Define the CSS rules
styleSheet.innerText = `
body {
	display: grid;
	grid-template-columns: 1fr 1fr;
	width: 80em
}

.details, .global-max-info, .explanation-section, h2, .full-text-display {
	display: none !important;
}
`;

// Append the <style> element to the <head>
document.head.appendChild(styleSheet);

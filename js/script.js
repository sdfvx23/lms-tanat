// Form Validation and Common Functions

// Email validation regex
const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

// Validate email
function validateEmail(email) {
    return emailRegex.test(email);
}

// Validate password (min 6 characters)
function validatePassword(password) {
    return password.length >= 6;
}

// Validate required field
function validateFieldRequired(value) {
    return value.trim().length > 0;
}

// Show error message
function showError(element, message) {
    const errorElement = element.nextElementSibling;
    if (errorElement && errorElement.classList.contains('error')) {
        errorElement.textContent = message;
        errorElement.style.display = 'block';
    } else {
        const errorDiv = document.createElement('div');
        errorDiv.className = 'error';
        errorDiv.textContent = message;
        errorDiv.style.display = 'block';
        element.parentNode.insertBefore(errorDiv, element.nextSibling);
    }
    element.style.borderColor = '#e74c3c';
}

// Clear error message
function clearError(element) {
    const errorElement = element.nextElementSibling;
    if (errorElement && errorElement.classList.contains('error')) {
        errorElement.style.display = 'none';
    }
    element.style.borderColor = '#e0e0e0';
}

// Login form validation
function validateLoginForm(email, password) {
    let isValid = true;

    // Email validation
    const emailInput = document.querySelector('input[type="email"]');
    if (!validateEmail(email)) {
        showError(emailInput, 'Пожалуйста, введите корректный email');
        isValid = false;
    } else {
        clearError(emailInput);
    }

    // Password validation
    const passwordInput = document.querySelector('input[type="password"]');
    if (!validatePassword(password)) {
        showError(passwordInput, 'Пароль должен содержать минимум 6 символов');
        isValid = false;
    } else {
        clearError(passwordInput);
    }

    return isValid;
}

// Registration form validation
function validateRegistrationForm(formData) {
    let isValid = true;

    // Name validation
    if (!validateFieldRequired(formData.name)) {
        const nameInput = document.querySelector('input[name="name"]');
        showError(nameInput, 'Пожалуйста, введите ваше имя');
        isValid = false;
    }

    // Email validation
    if (!validateEmail(formData.email)) {
        const emailInput = document.querySelector('input[type="email"]');
        showError(emailInput, 'Пожалуйста, введите корректный email');
        isValid = false;
    }

    // Password validation
    if (!validatePassword(formData.password)) {
        const passwordInput = document.querySelector('input[name="password"]');
        showError(passwordInput, 'Пароль должен содержать минимум 6 символов');
        isValid = false;
    }

    // Confirm password validation
    if (formData.password !== formData.confirmPassword) {
        const confirmInput = document.querySelector('input[name="confirmPassword"]');
        showError(confirmInput, 'Пароли не совпадают');
        isValid = false;
    }

    return isValid;
}

// Handle form submission simulation
function handleFormSubmit(e, formType) {
    e.preventDefault();

    if (formType === 'login') {
        const email = document.querySelector('input[type="email"]').value;
        const password = document.querySelector('input[type="password"]').value;

        if (validateLoginForm(email, password)) {
            // Simulate successful login
            alert('Добро пожаловать! Переход на панель...');
            // In real application, this would submit to a server
        }
    }
}

// Highlight active navigation link
function setActiveNavLink() {
    const currentPage = window.location.pathname.split('/').pop() || 'index.html';
    const navLinks = document.querySelectorAll('nav a');
    
    navLinks.forEach(link => {
        const href = link.getAttribute('href');
        if (href && href.includes(currentPage)) {
            link.classList.add('active');
        } else {
            link.classList.remove('active');
        }
    });
}

// Initialize on page load
document.addEventListener('DOMContentLoaded', function() {
    setActiveNavLink();

    // Add input validation listeners
    const emailInputs = document.querySelectorAll('input[type="email"]');
    emailInputs.forEach(input => {
        input.addEventListener('blur', function() {
            if (this.value && !validateEmail(this.value)) {
                showError(this, 'Пожалуйста, введите корректный email');
            } else {
                clearError(this);
            }
        });
    });

    const passwordInputs = document.querySelectorAll('input[type="password"]');
    passwordInputs.forEach(input => {
        input.addEventListener('blur', function() {
            if (this.value && !validatePassword(this.value)) {
                showError(this, 'Пароль должен содержать минимум 6 символов');
            } else {
                clearError(this);
            }
        });
    });

    // Add focus listeners to clear errors
    const inputs = document.querySelectorAll('input, textarea, select');
    inputs.forEach(input => {
        input.addEventListener('focus', function() {
            clearError(this);
        });
    });
});

// Table search/filter functionality
function filterTable(tableId, searchTerm) {
    const table = document.getElementById(tableId);
    if (!table) return;

    const rows = table.querySelectorAll('tbody tr');
    const searchTermLower = searchTerm.toLowerCase();

    rows.forEach(row => {
        const text = row.textContent.toLowerCase();
        row.style.display = text.includes(searchTermLower) ? '' : 'none';
    });
}

// Export table to CSV
function exportTableToCSV(tableId, filename) {
    const table = document.getElementById(tableId);
    if (!table) return;

    let csv = [];
    const rows = table.querySelectorAll('tr');

    rows.forEach(row => {
        const cells = row.querySelectorAll('td, th');
        const rowData = Array.from(cells).map(cell => {
            let text = cell.textContent.trim();
            // Escape quotes and wrap in quotes if needed
            text = '"' + text.replace(/"/g, '""') + '"';
            return text;
        });
        csv.push(rowData.join(','));
    });

    // Create and download file
    const csvContent = 'data:text/csv;charset=utf-8,' + csv.join('\n');
    const link = document.createElement('a');
    link.href = encodeURI(csvContent);
    link.download = filename || 'export.csv';
    link.click();
}

// Print page content
function printContent(elementId) {
    const element = document.getElementById(elementId) || document.body;
    const printWindow = window.open('', '_blank');
    printWindow.document.write('<html><head><title>Печать</title>');
    printWindow.document.write('<link rel="stylesheet" href="css/style.css">');
    printWindow.document.write('</head><body>');
    printWindow.document.write(element.innerHTML);
    printWindow.document.write('</body></html>');
    printWindow.document.close();
    printWindow.print();
}

// Logout function
function logout() {
    if (confirm('Вы уверены, что хотите выйти?')) {
        // Redirect to home page
        window.location.href = '../index.html';
    }
}

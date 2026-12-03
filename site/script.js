
// MOBILE MENU
const menuToggle = document.getElementById("menuToggle");
const navbar = document.getElementById("navbar");

menuToggle.addEventListener("click", function () {
    navbar.classList.toggle("active");

    if (navbar.classList.contains("active")) {
        menuToggle.textContent = "✕";
        menuToggle.setAttribute("aria-label", "Fermer le menu");
    } else {
        menuToggle.textContent = "☰";
        menuToggle.setAttribute("aria-label", "Ouvrir le menu");
    }
});

// CLOSE MENU AFTER CLICKING A LINK
const navLinks = document.querySelectorAll("nav a");

navLinks.forEach(function (link) {
    link.addEventListener("click", function () {
        navbar.classList.remove("active");
        menuToggle.textContent = "☰";
        menuToggle.setAttribute("aria-label", "Ouvrir le menu");
    });
});

// CURRENT YEAR IN FOOTER
const footerText = document.querySelector("footer p:nth-of-type(1)");

if (footerText) {
    footerText.textContent =
        `© ${new Date().getFullYear()} TechNova. Tous droits réservés.`;
}

// CONSOLE MESSAGE
console.log("TechNova website loaded successfully!");

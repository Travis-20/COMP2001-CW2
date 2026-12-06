// Country Trust Trails - Login Authentication

const API_BASE_URL = "http://127.0.0.1:8000";

const loginForm = document.getElementById("loginForm");
const loginButton = document.getElementById("loginButton");
const loginMessage = document.getElementById("loginMessage");

function showMessage(message, type) {
    loginMessage.textContent = message;
    loginMessage.className = "message " + type;
}

sessionStorage.removeItem("access_token");

loginForm.addEventListener("submit", async function (event) {

    event.preventDefault();

    const email = document.getElementById("email")
        .value.trim().toLowerCase();

    const passwordInput = document.getElementById("password");
    const password = passwordInput.value;

    sessionStorage.removeItem("access_token");

    loginButton.disabled = true;
    loginButton.textContent = "Signing in...";
    loginMessage.textContent = "";

    try {

        const response = await fetch(
            `${API_BASE_URL}/auth/login`,
            {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify({ email, password })
            }
        );

        if (response.status === 401) {
            throw new Error("Invalid email or password.");
        }

        if (response.status === 422) {
            throw new Error("Please enter valid login details.");
        }

        if (!response.ok) {
            throw new Error("Authentication service unavailable.");
        }

        const data = await response.json();

        if (!data.access_token) {
            throw new Error("Access token was not received.");
        }

        const profileResponse = await fetch(
            `${API_BASE_URL}/profiles/me`,
            {
                method: "GET",
                headers: {
                    "Authorization": `Bearer ${data.access_token}`
                },
                cache: "no-store"
            }
        );

        // Authenticated users without a profile
        if (profileResponse.status === 404) {

            sessionStorage.setItem(
                "access_token",
                data.access_token
            );

            window.location.replace("profile.html");
            return;
        }

        if (!profileResponse.ok) {
            throw new Error("Unable to retrieve user profile.");
        }

        const profile = await profileResponse.json();

        sessionStorage.setItem(
            "access_token",
            data.access_token
        );

        if (profile.AccessRole === "Administrator") {

            window.location.replace("admin.html");

        } else if (profile.AccessRole === "GeneralUser") {

            window.location.replace("member.html");

        } else {

            throw new Error("Unrecognised user role.");

        }

    } catch (error) {

        sessionStorage.removeItem("access_token");

        if (error instanceof TypeError) {
            showMessage(
                "Unable to connect to the backend service.",
                "error"
            );
        } else {
            showMessage(error.message, "error");
        }

    } finally {

        passwordInput.value = "";
        loginButton.disabled = false;
        loginButton.textContent = "Sign In";

    }

});

loginButton.disabled = false;

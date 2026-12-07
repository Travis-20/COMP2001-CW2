// Country Trust Trails - Profile Management

const API_BASE_URL = "http://127.0.0.1:8000";
const accessToken = sessionStorage.getItem("access_token");

const profileForm = document.getElementById("profileForm");
const profileMessage = document.getElementById("profileMessage");
const profileContent = document.getElementById("profileContent");
const saveButton = document.getElementById("saveButton");
const logoutButton = document.getElementById("logoutButton");

const params = new URLSearchParams(window.location.search);
const requestedId = params.get("id");

let profileId = null;
let createMode = false;
let dashboardPage = "member.html";

function showMessage(message, type) {
    profileMessage.textContent = message;
    profileMessage.className = "message " + type;
}

function logout() {
    sessionStorage.removeItem("access_token");
    window.location.replace("login.html");
}

logoutButton.addEventListener("click", logout);
logoutButton.disabled = false;

async function apiRequest(path, method = "GET", body = null) {

    const options = {
        method: method,
        headers: {
            "Authorization": `Bearer ${accessToken}`
        },
        cache: "no-store"
    };

    if (body !== null) {
        options.headers["Content-Type"] = "application/json";
        options.body = JSON.stringify(body);
    }

    const response = await fetch(
        `${API_BASE_URL}${path}`,
        options
    );

    if (response.status === 401) {
        logout();
        throw new Error("Session expired. Please sign in again.");
    }

    return response;
}

function setNavigation(page) {

    dashboardPage = page;

    document.getElementById("dashboardLink").href = page;
    document.getElementById("cancelLink").href = page;
}

function populateForm(profile) {

    profileId = profile.ProfileID;

    document.getElementById("username").value =
        profile.Username ?? "";

    document.getElementById("email").value =
        profile.Email ?? "";

    document.getElementById("location").value =
        profile.UserLocation ?? "";

    document.getElementById("preferredActivity").value =
        profile.PreferredActivityType ?? "";

    document.getElementById("accessRole").value =
        profile.AccessRole ?? "";
}

async function loadProfile() {

    if (!accessToken) {
        logout();
        return;
    }

    try {

        const response = await apiRequest("/profiles/me");

        // Verified users without an existing profile
        if (response.status === 404) {

            if (requestedId !== null) {
                throw new Error("Access denied.");
            }

            const authResponse = await apiRequest("/auth/check");

            if (!authResponse.ok) {
                throw new Error("Unable to verify your account.");
            }

            const account = await authResponse.json();

            createMode = true;

            document.getElementById("location")
    .closest(".form-group").hidden = true;

document.getElementById("preferredActivity")
    .closest(".form-group").hidden = true;

document.querySelector(".field-note").textContent =
    "You can set your location and preferred activity after creating your profile.";

            document.getElementById("formTitle").textContent =
                "Create Profile";

            document.getElementById("email").value =
                account.email;

            document.getElementById("accessRole").value =
                "GeneralUser";

            saveButton.textContent = "Create Profile";

            setNavigation("login.html");

        } else {

            if (!response.ok) {
                throw new Error("Unable to retrieve profile.");
            }

            const currentUser = await response.json();

            if (currentUser.AccessRole === "Administrator") {
                setNavigation("admin.html");
            } else if (currentUser.AccessRole === "GeneralUser") {
                setNavigation("member.html");
            } else {
                throw new Error("Unrecognised user role.");
            }

            let targetProfile = currentUser;

            // Administrators can edit other profiles
            if (requestedId !== null) {

                if (!/^[1-9]\d*$/.test(requestedId)) {
                    throw new Error("Invalid profile ID.");
                }

                if (
                    currentUser.AccessRole !== "Administrator" &&
                    requestedId !== String(currentUser.ProfileID)
                ) {
                    throw new Error("Access denied.");
                }

                const targetResponse = await apiRequest(
                    `/profiles/${requestedId}`
                );

                if (targetResponse.status === 403) {
                    throw new Error("Access denied.");
                }

                if (targetResponse.status === 404) {
                    throw new Error("Profile not found.");
                }

                if (!targetResponse.ok) {
                    throw new Error("Unable to retrieve profile.");
                }

                targetProfile = await targetResponse.json();
            }

            populateForm(targetProfile);
        }

        profileMessage.textContent = "";
        profileContent.hidden = false;
        saveButton.disabled = false;

    } catch (error) {

        profileContent.hidden = true;
        showMessage(error.message, "error");

    }
}

profileForm.addEventListener("submit", async function (event) {

    event.preventDefault();

    const username = document.getElementById("username")
        .value.trim();

    const location = document.getElementById("location")
        .value.trim();

    const preferredActivity = document.getElementById(
        "preferredActivity"
    ).value;

    if (username.length < 1 || username.length > 50) {
        showMessage(
            "Username must contain 1 to 50 characters.",
            "error"
        );
        return;
    }

    if (location.length > 100) {
        showMessage(
            "Location cannot exceed 100 characters.",
            "error"
        );
        return;
    }

    if (!["", "Hike", "Run", "Bike"].includes(preferredActivity)) {
        showMessage("Invalid preferred activity.", "error");
        return;
    }

    const body = createMode
    ? {
        username: username
    }
    : {
        username: username,
        user_location: location || null,
        preferred_activity_type: preferredActivity || null
    };

    saveButton.disabled = true;
    saveButton.textContent = "Saving...";
    profileMessage.textContent = "";

    try {

        if (!createMode && profileId === null) {
            throw new Error("Profile has not been loaded.");
        }

        const response = createMode
            ? await apiRequest("/profiles", "POST", body)
            : await apiRequest(`/profiles/${profileId}`, "PUT", body);

        if (response.status === 409) {
            throw new Error("Username or profile already exists.");
        }

        if (response.status === 422) {
            throw new Error("Invalid profile information.");
        }

        if (response.status === 403) {
            throw new Error("Access denied.");
        }

        if (response.status === 404) {
            throw new Error("Profile not found.");
        }

        if (!response.ok) {
            throw new Error("Unable to save profile.");
        }

        if (createMode) {

            window.location.replace("member.html");
            return;

        }

        showMessage("Profile updated successfully.", "success");

    } catch (error) {

        showMessage(error.message, "error");

    } finally {

        saveButton.disabled = false;
        saveButton.textContent = createMode
            ? "Create Profile"
            : "Save Changes";

    }
});

loadProfile();

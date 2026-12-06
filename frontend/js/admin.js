// Country Trust Trails - Administrator Dashboard

const API_BASE_URL = "http://127.0.0.1:8000";
const accessToken = sessionStorage.getItem("access_token");

const dashboardMessage = document.getElementById("dashboardMessage");
const adminContent = document.getElementById("adminContent");
const logoutButton = document.getElementById("logoutButton");
const searchInput = document.getElementById("searchInput");

let profiles = [];
let currentAdminId = null;

function showMessage(message, type) {
    dashboardMessage.textContent = message;
    dashboardMessage.className = "message " + type;
}

function logout() {
    sessionStorage.removeItem("access_token");
    window.location.replace("login.html");
}

logoutButton.addEventListener("click", logout);
logoutButton.disabled = false;

async function apiRequest(path, method = "GET") {

    const response = await fetch(`${API_BASE_URL}${path}`, {
        method: method,
        headers: {
            "Authorization": `Bearer ${accessToken}`
        },
        cache: "no-store"
    });

    if (response.status === 401) {
        logout();
        throw new Error("Session expired.");
    }

    if (response.status === 403) {
        throw new Error("Access denied.");
    }

    if (!response.ok) {
        throw new Error("Unable to complete the requested operation.");
    }

    return response.json();
}

function updateStatistics() {

    document.getElementById("totalProfiles").textContent =
        profiles.length;

    document.getElementById("totalMembers").textContent =
        profiles.filter(
            profile => profile.AccessRole === "GeneralUser"
        ).length;

    document.getElementById("totalAdmins").textContent =
        profiles.filter(
            profile => profile.AccessRole === "Administrator"
        ).length;
}

function renderProfiles(profileList) {

    const tableBody = document.getElementById("profilesBody");
    tableBody.replaceChildren();

    if (profileList.length === 0) {

        const row = document.createElement("tr");
        const cell = document.createElement("td");

        cell.colSpan = 7;
        cell.textContent = "No profiles found.";

        row.appendChild(cell);
        tableBody.appendChild(row);
        return;
    }

    profileList.forEach(profile => {

        const row = document.createElement("tr");

        const values = [
            profile.ProfileID,
            profile.Username,
            profile.Email,
            profile.UserLocation,
            profile.PreferredActivityType,
            profile.AccessRole
        ];

        values.forEach(value => {

            const cell = document.createElement("td");
            cell.textContent = value ?? "Not available";
            row.appendChild(cell);

        });

        const actions = document.createElement("td");
        actions.className = "action-buttons";

        // Edit profile
        const editButton = document.createElement("a");

        editButton.textContent = "Edit";
        editButton.className = "btn-edit";
        editButton.href =
            `profile.html?id=${encodeURIComponent(profile.ProfileID)}`;

        actions.appendChild(editButton);

        // Delete profile
        const deleteButton = document.createElement("button");

        deleteButton.textContent = "Delete";
        deleteButton.className = "btn-delete";
        deleteButton.type = "button";

        // Prevent accidental deletion of the current administrator
        deleteButton.disabled =
            profile.ProfileID === currentAdminId;

        deleteButton.addEventListener("click", () => {
            deleteProfile(profile, deleteButton);
        });

        actions.appendChild(deleteButton);

        row.appendChild(actions);
        tableBody.appendChild(row);
    });
}

function filterProfiles() {

    const search = searchInput.value.trim().toLowerCase();

    const filtered = profiles.filter(profile =>
        String(profile.Username ?? "").toLowerCase().includes(search) ||
        String(profile.Email ?? "").toLowerCase().includes(search)
    );

    renderProfiles(filtered);
}

searchInput.addEventListener("input", filterProfiles);

async function deleteProfile(profile, button) {

    const confirmed = window.confirm(
        `Permanently delete ${profile.Username} and their associated profile records?`
    );

    if (!confirmed) {
        return;
    }

    button.disabled = true;

    try {

        await apiRequest(
            `/profiles/${profile.ProfileID}`,
            "DELETE"
        );

        profiles = profiles.filter(
            item => item.ProfileID !== profile.ProfileID
        );

        updateStatistics();
        filterProfiles();

        showMessage("Profile deleted successfully.", "success");

    } catch (error) {

        button.disabled = false;
        showMessage(error.message, "error");

    }
}

async function loadAdminDashboard() {

    if (!accessToken) {
        logout();
        return;
    }

    try {

        const currentUser = await apiRequest("/profiles/me");

        if (currentUser.AccessRole === "GeneralUser") {
            window.location.replace("member.html");
            return;
        }

        if (currentUser.AccessRole !== "Administrator") {
            logout();
            return;
        }

        currentAdminId = currentUser.ProfileID;

        document.getElementById("username").textContent =
            currentUser.Username;

        profiles = await apiRequest("/profiles");

        if (!Array.isArray(profiles)) {
            throw new Error("Invalid profile list received.");
        }

        updateStatistics();
        renderProfiles(profiles);

        dashboardMessage.textContent = "";
        adminContent.hidden = false;

    } catch (error) {

        adminContent.hidden = true;
        showMessage(error.message, "error");

    }
}

loadAdminDashboard();

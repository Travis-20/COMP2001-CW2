// Country Trust Trails - Member Dashboard

const API_BASE_URL = "http://127.0.0.1:8000";

const accessToken = sessionStorage.getItem("access_token");

const dashboardMessage = document.getElementById(
    "dashboardMessage"
);

const memberContent = document.getElementById(
    "memberContent"
);

const logoutButton = document.getElementById(
    "logoutButton"
);


// Display dashboard messages
function showMessage(message, type) {
    dashboardMessage.textContent = message;
    dashboardMessage.className = "message " + type;
}


// End the current login session
function logout() {
    sessionStorage.removeItem("access_token");
    window.location.replace("login.html");
}


// Configure logout button
logoutButton.addEventListener("click", logout);
logoutButton.disabled = false;


// Safely display profile information
function setText(elementId, value) {
    document.getElementById(elementId).textContent =
        value ?? "Not available";
}


// Display saved trails
function displaySavedTrails(trails) {

    const tableBody = document.getElementById(
        "savedTrailsBody"
    );

    tableBody.replaceChildren();

    if (!Array.isArray(trails) || trails.length === 0) {

        const row = document.createElement("tr");
        const cell = document.createElement("td");

        cell.colSpan = 3;
        cell.textContent = "No saved trails available.";

        row.appendChild(cell);
        tableBody.appendChild(row);

        return;
    }

    trails.forEach(function (trail) {

        const row = document.createElement("tr");

        const values = [
            trail.TrailName,
            trail.TrailLocation,
            trail.DifficultyRating
        ];

        values.forEach(function (value) {

            const cell = document.createElement("td");

            cell.textContent = value ?? "Not available";

            row.appendChild(cell);

        });

        tableBody.appendChild(row);

    });

}


// Retrieve member profile from the backend
async function loadMemberDashboard() {

    // Prevent access without an authentication token
    if (!accessToken) {
        logout();
        return;
    }

    try {

        const response = await fetch(
            `${API_BASE_URL}/profiles/me`,
            {
                method: "GET",
                headers: {
                    "Authorization": `Bearer ${accessToken}`
                },
                cache: "no-store"
            }
        );

        // Handle invalid or expired authentication
        if (response.status === 401) {
            logout();
            return;
        }

        if (response.status === 404) {
            throw new Error("User profile not found.");
        }

        if (!response.ok) {
            throw new Error(
                "Unable to retrieve member profile."
            );
        }

        const profile = await response.json();

        // Redirect administrators to their dashboard
        if (profile.AccessRole === "Administrator") {
            window.location.replace("admin.html");
            return;
        }

        // Prevent access by unrecognised roles
        if (profile.AccessRole !== "GeneralUser") {
            logout();
            return;
        }

        // Display personal information
        setText("username", profile.Username);
        setText("email", profile.Email);
        setText("location", profile.UserLocation);

        setText(
            "preferredActivity",
            profile.PreferredActivityType
        );

        setText("accessRole", profile.AccessRole);


        // Display activity statistics
        setText(
            "totalActivities",
            profile.TotalActivitiesLogged ?? 0
        );

        setText(
            "totalDistance",
            profile.TotalDistanceMiles ?? 0
        );

        setText(
            "totalDuration",
            profile.TotalDurationMinutes ?? 0
        );

        setText(
            "totalReviews",
            profile.TotalReviewsWritten ?? 0
        );

        setText(
            "totalSavedTrails",
            profile.TotalSavedTrails ?? 0
        );


        // Display subscription information
        setText(
            "subscriptionTier",
            profile.CurrentSubscriptionTier
        );

        setText(
            "nextBillingDate",
            profile.NextBillingDate
        );


        // Display saved trails
        displaySavedTrails(profile.SavedTrails);


        // Reveal dashboard after successful authentication
        dashboardMessage.textContent = "";
        memberContent.hidden = false;

    } catch (error) {

        memberContent.hidden = true;

        if (error instanceof TypeError) {

            showMessage(
                "Unable to connect to the backend service.",
                "error"
            );

        } else {

            showMessage(error.message, "error");

        }

    }

}


// Load dashboard when the page opens
loadMemberDashboard();

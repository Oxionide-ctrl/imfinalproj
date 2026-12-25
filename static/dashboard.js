// Get dashboard data from Flask
const data = window.dashboardData || {};

// 1. RESERVATIONS BY BOOKING STATUS
new Chart(document.getElementById("reservationChart"), {
    type: "pie",
    data: {
        labels: data.reservation_labels || [
            "Reserved",
            "Checked-in",
            "Checked-out",
            "Cancelled"
        ],
        datasets: [{
            data: data.reservation_values || [0, 0, 0, 0],
            backgroundColor: [
                "#c49a6c",
                "#8b5e3c",
                "#d6b56d",
                "#a88f82"
            ]
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: true
    }
});

// 2. OCCUPANCY BY ROOM TYPE
new Chart(document.getElementById("occupancyChart"), {
    type: "bar",
    data: {
        labels: data.occupancy_labels || [
            "Standard",
            "Deluxe",
            "Family",
            "Suite"
        ],
        datasets: [{
            label: "Occupied Rooms",
            data: data.occupancy_values || [0, 0, 0, 0],
            backgroundColor: "#a87950",
            borderRadius: 6
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: true,
        scales: {
            y: {
                beginAtZero: true,
                ticks: {
                    precision: 0
                }
            }
        }
    }
});

// 3. PAYMENT COLLECTION OVER TIME
new Chart(document.getElementById("paymentChart"), {
    type: "line",
    data: {
        labels: data.payment_labels || [],
        datasets: [{
            label: "Amount Collected (₱)",
            data: data.payment_values || [],
            borderColor: "#8b5e3c",
            backgroundColor: "rgba(196, 154, 108, 0.2)",
            fill: true,
            tension: 0.3
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: true,
        scales: {
            y: {
                beginAtZero: true
            }
        }
    }
});

// 4. ROOM AVAILABILITY
new Chart(document.getElementById("availabilityChart"), {
    type: "doughnut",
    data: {
        labels: data.availability_labels || [
            "Available",
            "Maintenance",
            "Inactive"
        ],
        datasets: [{
            data: data.availability_values || [0, 0, 0],
            backgroundColor: [
                "#8b9b73",
                "#d6b56d",
                "#a88f82"
            ]
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: true
    }
});

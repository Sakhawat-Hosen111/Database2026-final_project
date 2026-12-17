"use strict";

// Display the current date in the dashboard header.
const dateElement = document.getElementById("currentDate");

if (dateElement) {
    dateElement.textContent = new Intl.DateTimeFormat("en-US", {
        day: "numeric",
        month: "short",
        year: "numeric"
    }).format(new Date());
}

// Read dashboard information supplied by the Flask template.
const dashboardData = document.getElementById("dashboard-data");

if (dashboardData && typeof Chart !== "undefined") {

    const statusRows = JSON.parse(dashboardData.dataset.status || "[]");
    const categoryRows = JSON.parse(dashboardData.dataset.categories || "[]");

    // Visualize the distribution of collection request statuses.
    const statusCanvas = document.getElementById("statusChart");

    if (statusCanvas) {
        new Chart(statusCanvas, {
            type: "doughnut",
            data: {
                labels: statusRows.map(row => row.status),
                datasets: [{
                    data: statusRows.map(row => row.total),
                    backgroundColor: [
                        "#e5a23b",
                        "#5688c7",
                        "#23966b",
                        "#d86b6b"
                    ],
                    borderWidth: 3,
                    borderColor: "#ffffff",
                    hoverOffset: 7
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: "68%",
                plugins: {
                    legend: {
                        position: "bottom",
                        labels: {
                            usePointStyle: true,
                            padding: 20
                        }
                    }
                }
            }
        });
    }

    // Compare collection request volumes by waste category.
    const categoryCanvas = document.getElementById("categoryChart");

    if (categoryCanvas) {
        new Chart(categoryCanvas, {
            type: "bar",
            data: {
                labels: categoryRows.map(row => row.category_name),
                datasets: [{
                    label: "Requests",
                    data: categoryRows.map(row => row.total_requests),
                    backgroundColor: "#368b63",
                    borderRadius: 6,
                    maxBarThickness: 25
                }]
            },
            options: {
                indexAxis: "y",
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: false
                    }
                },
                scales: {
                    x: {
                        beginAtZero: true,
                        ticks: {
                            precision: 0
                        },
                        grid: {
                            color: "#edf0ed"
                        }
                    },
                    y: {
                        grid: {
                            display: false
                        }
                    }
                }
            }
        });
    }
}

/* ============================================================
   admin.js - Interactions pour les pages Admin/Agent
   ============================================================ */

document.addEventListener('DOMContentLoaded', function () {

  // Sidebar Toggle (Hide/Show)
  const sidebarToggle = document.getElementById('sidebarToggle');
  const sidebar = document.getElementById('adminSidebar');

  if (sidebarToggle && sidebar) {
    sidebarToggle.addEventListener('click', function () {
      sidebar.classList.toggle('is-hidden');
    });
  }

});
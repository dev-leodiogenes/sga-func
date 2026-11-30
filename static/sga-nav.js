
document.addEventListener("DOMContentLoaded", function () {
    const rota = window.location.pathname;
    let pagina = "";

    if (/Dashboard/i.test(rota)) pagina = "Painel";
    else if (/MyReportCard/i.test(rota)) pagina = "Meu boletim";
    else if (/Student/i.test(rota)) pagina = "Estudantes";
    else if (/Enrollment/i.test(rota)) pagina = "Matrículas";
    else if (/Assessment/i.test(rota)) pagina = "Avaliações";
    else if (/AcademicPeriod/i.test(rota)) pagina = "Períodos";
    else if (/StaffUser/i.test(rota)) pagina = "Usuários";
    else if (/Course/i.test(rota)) pagina = "Disciplinas";

    document.querySelectorAll(".navbar .nav-link-sga")
        .forEach(function (link) {
            if (link.textContent.trim() === pagina) {
                link.classList.add("sga-active");
                link.setAttribute("aria-current", "page");
            }
        });
});

module Web.View.Layout where

import Web.View.Prelude

defaultLayout :: (?context :: Request, ?request :: Request) => Html -> Html
defaultLayout inner = [hsx|
    <!DOCTYPE html>
    <html lang="pt-BR">
        <head>
            <meta charset="UTF-8" />
            <meta name="viewport" content="width=device-width, initial-scale=1" />
            <title>SGA - Sistema de Gestao Academica</title>
            <link rel="stylesheet" href="/static/prod.css" />
            <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
            <link rel="stylesheet" href="/static/app.css" />
            <script src="/static/sga-nav.js" defer></script>
        </head>
        <body>
            <nav class="navbar navbar-dark bg-dark mb-4">
                <div class="container">
                    <a class="navbar-brand sga-brand" href={CoursesAction}>
                    <i class="bi bi-mortarboard-fill"></i>
                    <span>SGA</span>
                </a>
                    <div class="d-flex gap-3">
                        {dashboardNavigation}
                        {studentsNavigation}
                        {reportCardNavigation}
                        {coursesNavigation}
                        {enrollmentsNavigation}
                        {assessmentsNavigation}
                        {academicPeriodsNavigation}
                        {staffUsersNavigation}
                        {authNavigation}
                    </div>
                </div>
            </nav>
            <main class="container pb-5">
                {renderFlashMessages}
                {inner}
            </main>
        </body>
    </html>
|]

authNavigation :: (?context :: Request, ?request :: Request) => Html
authNavigation =
    case currentUserOrNothing of
        Nothing -> [hsx|<a class="text-white" href={NewSessionAction}>Entrar</a>|]
        Just _ -> [hsx|
            <form method="POST" action={CreateLogoutAction}>
                <button class="btn btn-sm btn-outline-light nav-logout-btn" type="submit">
                    <i class="bi bi-box-arrow-right"></i>
                    <span>Sair</span>
                </button>
            </form>
        |]

mayListStudents :: (?context :: Request, ?request :: Request) => Bool
mayListStudents = case currentUserOrNothing of
    Just user ->
        user.role_ == "admin"
        || user.role_ == "coordenador"
        || user.role_ == "professor"
    Nothing -> False

maySeeDashboard :: (?context :: Request, ?request :: Request) => Bool
maySeeDashboard = mayListStudents

studentsNavigation :: (?context :: Request, ?request :: Request) => Html
studentsNavigation =
    if mayListStudents
        then [hsx|
            <a class="text-white nav-link-sga" href={StudentsAction}>
                <i class="bi bi-people-fill"></i>
                <span>Estudantes</span>
            </a>
        |]
        else mempty

coursesNavigation :: (?context :: Request, ?request :: Request) => Html
coursesNavigation =
    if isJust currentUserOrNothing
        then [hsx|
            <a class="text-white nav-link-sga" href={CoursesAction}>
                <i class="bi bi-journal-bookmark-fill"></i>
                <span>Disciplinas</span>
            </a>
        |]
        else mempty

dashboardNavigation :: (?context :: Request, ?request :: Request) => Html
dashboardNavigation =
    if maySeeDashboard
        then [hsx|
            <a class="text-white nav-link-sga" href={DashboardAction}>
                <i class="bi bi-grid-1x2-fill"></i>
                <span>Painel</span>
            </a>
        |]
        else mempty


enrollmentsNavigation :: (?context :: Request, ?request :: Request) => Html
enrollmentsNavigation =
    if mayListStudents
        then [hsx|
            <a class="text-white nav-link-sga" href={EnrollmentsAction}>
                <i class="bi bi-card-checklist"></i>
                <span>Matrículas</span>
            </a>
        |]
        else mempty


-- Administradores e professores podem consultar avaliacoes.
assessmentsNavigation :: (?context :: Request, ?request :: Request) => Html
assessmentsNavigation =
    if mayListStudents
        then [hsx|
            <a class="text-white nav-link-sga" href={AssessmentsAction}>
                <i class="bi bi-clipboard-data-fill"></i>
                <span>Avaliações</span>
            </a>
        |]
        else mempty


reportCardNavigation :: (?context :: Request, ?request :: Request) => Html
reportCardNavigation =
    case currentUserOrNothing of
        Just user | user.role_ == "aluno" ->
            [hsx|
                <a class="text-white nav-link-sga" href={MyReportCardAction}>
                    <i class="bi bi-file-earmark-bar-graph-fill"></i>
                    <span>Meu boletim</span>
                </a>
            |]
        _ -> mempty


-- Apenas administradores visualizam o gerenciamento de periodos.
academicPeriodsNavigation :: (?context :: Request, ?request :: Request) => Html
academicPeriodsNavigation =
    case currentUserOrNothing of
        Just user | user.role_ == "admin" ->
            [hsx|
                <a class="text-white nav-link-sga" href={AcademicPeriodsAction}>
                    <i class="bi bi-calendar3"></i>
                    <span>Períodos</span>
                </a>
            |]
        _ -> mempty


-- Apenas administradores visualizam o gerenciamento de usuários.
staffUsersNavigation :: (?context :: Request, ?request :: Request) => Html
staffUsersNavigation =
    case currentUserOrNothing of
        Just user | user.role_ == "admin" ->
            [hsx|
                <a class="text-white nav-link-sga" href={StaffUsersAction}>
                    <i class="bi bi-person-badge-fill"></i>
                    <span>Usuários</span>
                </a>
            |]
        _ -> mempty

module Web.View.Courses.Index where

import Web.View.Prelude

data IndexView = IndexView { courses :: [Course] }

instance View IndexView where
    html IndexView { .. } = [hsx|
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h1>Disciplinas</h1>
            {createCourseButton}
        </div>
        <p class="text-muted">Cadastro e consulta de disciplinas do SGA.</p>
        <table class="table table-striped">
            <thead>
                <tr>
                    <th>Codigo</th>
                    <th>Nome</th>
                    <th>Carga horaria</th>
                    <th>Ações</th>
                </tr>
            </thead>
            <tbody>
                {forEach courses renderCourse}
            </tbody>
        </table>
    |]

renderCourse :: Course -> Html
renderCourse course = [hsx|
    <tr>
        <td>{course.code}</td>
        <td>{course.name}</td>
        <td>{course.workloadHours}</td>
        <td>
            <a href={ShowCourseAction course.id} class="btn btn-sm btn-outline-primary sga-action-btn"><i class="bi bi-eye me-1"></i> Ver</a>
            {editCourseButton course}
        </td>
    </tr>
|]

createCourseButton :: Html
createCourseButton =
    if (currentUser.role_ == "admin" || currentUser.role_ == "coordenador")
        then [hsx|<a href={NewCourseAction} class="btn btn-primary sga-create-btn"><i class="bi bi-plus-lg me-1"></i> Cadastrar disciplina</a>|]
        else mempty

editCourseButton :: Course -> Html
editCourseButton course =
    if (currentUser.role_ == "admin" || currentUser.role_ == "coordenador")
        then [hsx|<a href={EditCourseAction course.id} class="btn btn-sm btn-outline-secondary sga-action-btn"><i class="bi bi-pencil-square me-1"></i> Editar</a>|]
        else mempty

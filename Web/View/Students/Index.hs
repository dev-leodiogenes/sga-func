module Web.View.Students.Index where

import Web.View.Prelude

data IndexView = IndexView { students :: [Student] }

instance View IndexView where
    html IndexView { .. } = [hsx|
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h1>Estudantes</h1>
            {createStudentButton}
        </div>
        <p class="text-muted">Cadastro e consulta de estudantes do SGA.</p>
        <table class="table table-striped">
            <thead>
                <tr>
                    <th>Matricula</th>
                    <th>Nome</th>
                    <th>E-mail</th>
                    <th>Ações</th>
                </tr>
            </thead>
            <tbody>
                {forEach students renderStudent}
            </tbody>
        </table>
    |]

renderStudent :: Student -> Html
renderStudent student = [hsx|
    <tr>
        <td>{student.registrationNumber}</td>
        <td>{student.name}</td>
        <td>{student.email}</td>
        <td>
            <a href={ShowStudentAction student.id} class="btn btn-sm btn-outline-primary sga-action-btn"><i class="bi bi-eye me-1"></i> Ver</a>
            {editStudentButton student}
        </td>
    </tr>
|]

createStudentButton :: Html
createStudentButton =
    if (currentUser.role_ == "admin" || currentUser.role_ == "coordenador")
        then [hsx|<a href={NewStudentAction} class="btn btn-primary"><i class="bi bi-plus-lg me-1"></i> Cadastrar estudante</a>|]
        else mempty

editStudentButton :: Student -> Html
editStudentButton student =
    if (currentUser.role_ == "admin" || currentUser.role_ == "coordenador")
        then [hsx|<a href={EditStudentAction student.id} class="btn btn-sm btn-outline-secondary sga-action-btn"><i class="bi bi-pencil-square me-1"></i> Editar</a>|]
        else mempty

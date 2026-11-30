module Web.View.StaffUsers.Show where

import Web.View.Prelude

data ShowView = ShowView
    { staffUser :: User
    , linkedCourses :: [Course]
    }

instance View ShowView where
    html ShowView { .. } = [hsx|
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1>Dados do profissional</h1>
                <p class="text-muted">
                    Informações do cadastro e disciplinas vinculadas.
                </p>
            </div>

            <a href={EditStaffUserAction staffUser.id}
               class="btn btn-primary">
                <i class="bi bi-pencil-square me-1"></i>
                Editar
            </a>
        </div>

        <div class="card mb-4">
            <div class="card-body">
                <dl class="row mb-0">
                    <dt class="col-sm-3">Nome</dt>
                    <dd class="col-sm-9">
                        {fromMaybe "Não informado" staffUser.name}
                    </dd>

                    <dt class="col-sm-3">E-mail</dt>
                    <dd class="col-sm-9">{staffUser.email}</dd>

                    <dt class="col-sm-3">Perfil</dt>
                    <dd class="col-sm-9">
                        {nomePerfilProfissional staffUser.role_}
                    </dd>
                </dl>
            </div>
        </div>

        <div class="card">
            <div class="card-body">
                <h2 class="h5">Disciplinas vinculadas</h2>
                {renderLinkedCourses linkedCourses}
            </div>
        </div>

        <a href={StaffUsersAction}
           class="btn btn-outline-secondary mt-3">
            Voltar
        </a>
    |]

renderLinkedCourses :: [Course] -> Html
renderLinkedCourses [] = [hsx|
    <p class="text-muted mb-0">
        Nenhuma disciplina vinculada.
    </p>
|]

renderLinkedCourses courses = [hsx|
    <ul class="list-group list-group-flush">
        {forEach courses renderLinkedCourse}
    </ul>
|]

renderLinkedCourse :: Course -> Html
renderLinkedCourse course = [hsx|
    <li class="list-group-item">
        {course.code} - {course.name}
    </li>
|]


nomePerfilProfissional :: Text -> Text
nomePerfilProfissional role
    | role == "professor" = "Professor"
    | role == "coordenador" = "Coordenador"
    | otherwise = "Não identificado"

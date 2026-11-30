module Web.View.StaffUsers.Edit where

import Web.View.Prelude

data EditView = EditView
    { user :: User
    , courses :: [Course]
    , selectedCourseIds :: [Id Course]
    }

instance View EditView where
    html EditView { .. } = [hsx|
        <div class="mb-4">
            <h1>Editar profissional</h1>
            <p class="text-muted">
                Atualize os dados e as disciplinas do profissional.
                A senha atual será mantida.
            </p>
        </div>

        <div class="card">
            <div class="card-body">
                {renderEditStaffForm user courses selectedCourseIds}
            </div>
        </div>

        <a href={StaffUsersAction}
           class="btn btn-outline-secondary mt-3">
            Voltar
        </a>
    |]

renderEditStaffForm :: User -> [Course] -> [Id Course] -> Html
renderEditStaffForm user courses selectedCourseIds =
    formFor' user (pathTo (UpdateStaffUserAction user.id)) [hsx|

        <div class="mb-3">
            <label for="name" class="form-label">
                Nome completo
            </label>
            <input type="text"
                   id="name"
                   name="name"
                   class="form-control"
                   value={fromMaybe "" user.name}
                   required />
        </div>

        <div class="mb-3">
            <label for="email" class="form-label">
                E-mail
            </label>
            <input type="email"
                   id="email"
                   name="email"
                   class="form-control"
                   value={user.email}
                   required />
        </div>

        <div class="mb-3">
            <label for="role" class="form-label">
                Perfil de acesso
            </label>
            <select id="role"
                    name="role"
                    class="form-select"
                    onchange="var lista=document.getElementById('courseIds');var coord=this.value==='coordenador';if(coord){for(var i=0;i<lista.options.length;i++){lista.options[i].selected=false;}}lista.disabled=coord;"
                    required>
                <option value="professor"
                        selected={user.role_ == "professor"}>
                    Professor
                </option>
                <option value="coordenador"
                        selected={user.role_ == "coordenador"}>
                    Coordenador
                </option>
            </select>
        </div>

        <div class="mb-3">
            <label for="courseIds" class="form-label">
                Disciplinas ministradas
            </label>

            <select id="courseIds"
                    name="courseIds"
                    class="form-select"
                    multiple="multiple"
                    size="6"
                    disabled={user.role_ == "coordenador"}>
                {forEach courses (renderCourseOption selectedCourseIds)}
            </select>

            <div class="form-text">
                Professores precisam ter pelo menos uma disciplina.
                Use Ctrl para selecionar varias.
                Coordenadores devem deixar em branco.
            </div>
        </div>

        <button type="submit" class="btn btn-primary">
            <i class="bi bi-check-lg me-1"></i>
            Salvar alterações
        </button>
    |]

renderCourseOption :: [Id Course] -> Course -> Html
renderCourseOption selectedIds course = [hsx|
    <option value={course.id}
            selected={course.id `elem` selectedIds}>
        {course.code} - {course.name}
    </option>
|]

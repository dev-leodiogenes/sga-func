module Web.View.StaffUsers.Index where

import Web.View.Prelude

data IndexView = IndexView
    { staffUsers :: [User]
    }

instance View IndexView where
    html IndexView { .. } = [hsx|
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1>Gerenciar usuários</h1>
                <p class="text-muted">
                    Professores e coordenadores cadastrados no sistema.
                </p>
            </div>

            <a href={NewStaffUserAction}
               class="btn btn-primary sga-create-btn">
                <i class="bi bi-plus-lg me-1"></i> Cadastrar profissional
            </a>
        </div>

        {if null staffUsers
            then emptyMessage
            else renderStaffTable staffUsers}
    |]

emptyMessage :: Html
emptyMessage = [hsx|
    <div class="alert alert-info">
        Nenhum professor ou coordenador cadastrado.
    </div>
|]

renderStaffTable :: [User] -> Html
renderStaffTable users = [hsx|
    <table class="table table-striped">
        <thead>
            <tr>
                <th>Nome</th>
                <th>E-mail</th>
                <th>Perfil</th>
                <th>Ações</th>
            </tr>
        </thead>
        <tbody>
            {forEach users renderStaffUser}
        </tbody>
    </table>
|]

renderStaffUser :: User -> Html
renderStaffUser user = [hsx|
    <tr>
        <td>{nomeUsuario user}</td>
        <td>{user.email}</td>
        <td>{nomePerfil user.role_}</td>
        <td>
            <a href={ShowStaffUserAction user.id}
               class="btn btn-sm btn-outline-primary sga-action-btn me-1">
                <i class="bi bi-eye me-1"></i> Ver
            </a>
            <a href={EditStaffUserAction user.id}
               class="btn btn-sm btn-outline-secondary sga-action-btn">
                <i class="bi bi-pencil-square me-1"></i> Editar
            </a>
        </td>
    </tr>
|]

nomeUsuario :: User -> Text
nomeUsuario user =
    case user.name of
        Just name -> name
        Nothing -> "Não informado"

nomePerfil :: Text -> Text
nomePerfil role =
    case role of
        "professor" -> "Professor"
        "coordenador" -> "Coordenador"
        _ -> "Outro"

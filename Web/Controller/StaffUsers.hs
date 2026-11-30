module Web.Controller.StaffUsers where

import Web.Controller.Prelude
import Web.View.StaffUsers.Index
import Web.View.StaffUsers.New
import Web.View.StaffUsers.Edit
import Web.View.StaffUsers.Show
import Application.Helper.Permissoes
import IHP.AuthSupport.Authentication (hashPassword)
import IHP.TypedSql (typedSql, sqlQueryTyped, sqlExecTyped)
import qualified Data.Text as T
import Data.Coerce (coerce)
import Application.Helper.CadastroProfissional
    ( ErroCadastro (EmailJaCadastrado)
    , validarCadastroProfissional
    , validarEdicaoProfissional
    , mensagemErroCadastro
    )
import Control.Monad.Except (runExceptT, throwError)
import Control.Monad.IO.Class (liftIO)

instance Controller StaffUsersController where
    beforeAction = do
        ensureIsUser
        requirePasswordChange
        accessDeniedUnless
            (papelDoBanco currentUser.role_ == Just Administrador)


    action ShowStaffUserAction { staffUserId } = do
        staffUser <- fetch staffUserId

        accessDeniedUnless
            (staffUser.role_ == "professor"
                || staffUser.role_ == "coordenador")

        courses <- query @Course |> orderByAsc #name |> fetch

        links <- query @ProfessorCourse
            |> filterWhere (#professorId, coerce staffUserId)
            |> fetch

        let linkedCourseIds :: [Id Course]
            linkedCourseIds =
                map (\link -> coerce link.courseId) links

        let linkedCourses = filter
                (\course -> course.id `elem` linkedCourseIds)
                courses

        render ShowView { .. }

    action StaffUsersAction = do
        users <- query @User |> fetch

        let staffUsers = filter
                (\usuario ->
                    usuario.role_ == "professor"
                    || usuario.role_ == "coordenador")
                users

        render IndexView { .. }

    action NewStaffUserAction = do
        let user = newRecord @User
        courses <- query @Course |> orderByAsc #name |> fetch
        render NewView { .. }

    action CreateStaffUserAction = do
        let name = T.strip (param @Text "name")
        let email = T.toLower (T.strip (param @Text "email"))
        let role = param @Text "role"
        let initialPassword = param @Text "initialPassword"
        let user = newRecord @User
        courses <- query @Course |> orderByAsc #name |> fetch

        let courseIds = paramList @(Id Course) "courseIds"
        let selectedCourses = filter
                (\course -> course.id `elem` courseIds)
                courses

        resultado <- runExceptT $ do
            either throwError pure $
                validarCadastroProfissional
                    name email role initialPassword
                    (length courseIds)
                    (length selectedCourses)

            existingUsers <- liftIO $ sqlQueryTyped [typedSql|
                SELECT id FROM users
                WHERE lower(email) = lower(${email})
                LIMIT 1
            |]

            when (not (null existingUsers)) $
                throwError EmailJaCadastrado

        case resultado of
            Left erro -> do
                setErrorMessage (mensagemErroCadastro erro)
                render NewView { .. }

            Right () -> do
                passwordHash <- hashPassword initialPassword

                let newUser = newRecord @User
                        |> set #name (Just name)
                        |> set #email email
                        |> set #passwordHash passwordHash
                        |> set #role_ role
                        |> set #mustChangePassword True

                _ <- withTransaction do
                    createdUser <- createRecord newUser

                    forM_ selectedCourses \course -> do
                        let professorId :: Id User
                            professorId = createdUser.id

                        let courseId :: Id Course
                            courseId = course.id

                        _ <- sqlExecTyped [typedSql|
                            INSERT INTO professor_courses
                                (professor_id, course_id)
                            VALUES
                                (${professorId}, ${courseId})
                        |]
                        pure ()

                    pure createdUser

                setSuccessMessage "Profissional cadastrado com sucesso."
                redirectTo StaffUsersAction


    action EditStaffUserAction { staffUserId } = do
        user <- fetch staffUserId

        accessDeniedUnless
            (user.role_ == "professor" || user.role_ == "coordenador")

        courses <- query @Course |> orderByAsc #name |> fetch

        links <- query @ProfessorCourse
            |> filterWhere (#professorId, coerce staffUserId)
            |> fetch

        let selectedCourseIds :: [Id Course]
            selectedCourseIds =
                map (\link -> coerce link.courseId) links

        render EditView { .. }

    action UpdateStaffUserAction { staffUserId } = do
        originalUser <- fetch staffUserId

        accessDeniedUnless
            (originalUser.role_ == "professor"
                || originalUser.role_ == "coordenador")

        let name = T.strip (param @Text "name")
        let email = T.toLower (T.strip (param @Text "email"))
        let role = param @Text "role"

        courses <- query @Course |> orderByAsc #name |> fetch

        let courseIds = paramList @(Id Course) "courseIds"
        let selectedCourseIds = courseIds

        let selectedCourses = filter
                (\course -> course.id `elem` courseIds)
                courses

        let user = originalUser
                |> set #name (Just name)
                |> set #email email
                |> set #role_ role

        resultado <- runExceptT $ do
            either throwError pure $
                validarEdicaoProfissional
                    name email role
                    (length courseIds)
                    (length selectedCourses)

            existingUsers <- liftIO $ sqlQueryTyped [typedSql|
                SELECT id FROM users
                WHERE lower(email) = lower(${email})
                  AND id <> ${staffUserId}
                LIMIT 1
            |]

            when (not (null existingUsers)) $
                throwError EmailJaCadastrado

        case resultado of
            Left erro -> do
                setErrorMessage (mensagemErroCadastro erro)
                render EditView { .. }

            Right () -> do
                _ <- withTransaction do
                    updatedUser <- updateRecord user

                    _ <- sqlExecTyped [typedSql|
                        DELETE FROM professor_courses
                        WHERE professor_id = ${staffUserId}
                    |]

                    forM_ selectedCourses \course -> do
                        let professorId :: Id User
                            professorId = staffUserId

                        let courseId :: Id Course
                            courseId = course.id

                        _ <- sqlExecTyped [typedSql|
                            INSERT INTO professor_courses
                                (professor_id, course_id)
                            VALUES
                                (${professorId}, ${courseId})
                        |]
                        pure ()

                    pure updatedUser

                setSuccessMessage
                    "Profissional atualizado com sucesso."
                redirectTo StaffUsersAction

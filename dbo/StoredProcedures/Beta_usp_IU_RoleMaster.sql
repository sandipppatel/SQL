CREATE PROCEDURE [Beta_usp_IU_RoleMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update RoleMaster for individual 
/*
	Parameters	: Exec [Usp_IU_RoleMaster] 1,N'Admin'
*/
-- =============================================
	@RoleID INT = 0
	,@RoleName VARCHAR(100) = NULL
	,@CompanyID TINYINT=NULL
	,@CompanyUserTypeID INT =NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@CompanyUserTypeID=0)
			BEGIN
				SET @CompanyUserTypeID=NULL
			END
		IF (
				NOT EXISTS (
					SELECT 1
					FROM RoleMaster WITH (NOLOCK)
					WHERE RoleID = @RoleID
					)
				)
		BEGIN
			INSERT INTO [dbo].RoleMaster (RoleName,CompanyID,CompanyUserTypeID )
			VALUES (@RoleName,@CompanyID ,@CompanyUserTypeID)

			SET @ID = IDENT_CURRENT('RoleMaster')
		END
		ELSE
		BEGIN
			UPDATE [dbo].RoleMaster
			SET RoleName = @RoleName,CompanyID=@CompanyID
			,CompanyUserTypeID=@CompanyUserTypeID
			WHERE RoleID = @RoleID

			SET @ID = @RoleID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO


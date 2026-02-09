

CREATE PROCEDURE [Beta_usp_IU_UserRoles]
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related, this is used for dynamic permission for user 
--					need to access action and controller method

-- =============================================
	@UserID int=0
	,@RoleID INT = 0
	,@CompanyID TINYINT = NULL
	,@CreatedOrModifiedBy INT = 0
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SELECT @CompanyID=CompanyID FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID
			END
		IF (@RoleID<> 0 AND @UserID<>0)
			BEGIN
				IF (NOT EXISTS (
						SELECT 1
						FROM UserRoles WITH (NOLOCK)
						WHERE RoleID = @RoleID AND UserID=@UserID
						)
					)
				BEGIN
					INSERT INTO [dbo].UserRoles(RoleID,UserID,CompanyID)
					VALUES (@RoleID,@UserID,@CompanyID)

					SET @ID = IDENT_CURRENT('UserRoles')

					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID,ExistingID)
					SELECT 'UserRoles','Add Secondary Roles',@UserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID,@RoleID
				END			
			END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO


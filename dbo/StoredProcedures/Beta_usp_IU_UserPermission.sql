

CREATE PROCEDURE [Beta_usp_IU_UserPermission]
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related, this is used for dynamic permission for user 
--					need to access action and controller method

-- =============================================
	@UserID int=0
	,@PermissionID INT = 0
	,@CreatedOrModifiedBy INT=0
	,@CompanyID TINYINT = 0
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SELECT @CompanyID=CompanyID FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID
			END
		IF (@UserID<> 0 AND @PermissionID<>0)
			BEGIN
				IF (NOT EXISTS (
						SELECT 1
						FROM UserPermission WITH (NOLOCK)
						WHERE UserID = @UserID AND PermissionID=@PermissionID
						)
					)
				BEGIN
					INSERT INTO [dbo].UserPermission (UserID,PermissionID,CompanyID)
					VALUES (@UserID,@PermissionID,@CompanyID)

					SET @ID = IDENT_CURRENT('UserPermission')

					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID,ExistingID)
					SELECT 'UserPermission','Add User Permission',@UserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID,@PermissionID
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


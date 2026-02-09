

CREATE PROCEDURE [Beta_usp_IU_RolePermission]
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: current this table is not used at any related, this is used for dynamic permission for user 
--					need to access action and controller method

-- =============================================
	@RoleID int=0
	,@PermissionID INT = 0
	,@CreatedOrModifiedBy INT=0
	,@CompanyID TINYINT=NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SELECT @CompanyID=CompanyID FROM RoleMaster WITH(NOLOCK) WHERE RoleID=@RoleID
			END
		IF (@RoleID<> 0 AND @PermissionID<>0)
			BEGIN
				IF (NOT EXISTS (
						SELECT 1
						FROM RolePermission WITH (NOLOCK)
						WHERE RoleID = @RoleID AND PermissionID=@PermissionID
						)
					)
				BEGIN
					INSERT INTO [dbo].RolePermission (RoleID,PermissionID,CompanyID )
					VALUES (@RoleID,@PermissionID,@CompanyID )

					SET @ID = IDENT_CURRENT('RolePermission')

					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID,ExistingID)
					SELECT 'RolePermission','Add Role Permission',@RoleID,@CreatedOrModifiedBy,GETDATE(),@CompanyID,@PermissionID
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


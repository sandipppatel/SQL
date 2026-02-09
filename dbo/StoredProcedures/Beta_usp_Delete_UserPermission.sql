

CREATE PROCEDURE [Beta_usp_Delete_UserPermission]
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method
-- =============================================
@UserID int =0
,@PermissionID int = 0
,@CreatedOrModifiedBy INT=0
,@CompanyID TINYINT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			Delete FROM UserPermission 
				where PermissionID=@PermissionID
					and UserID=@UserID

					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID,ExistingID)
					SELECT 'UserPermission','Delete User Permission',@UserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID,@PermissionID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


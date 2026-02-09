
CREATE PROCEDURE [Beta_usp_Delete_RolePermission]
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method
-- =============================================
@RoleID int =0
,@PermissionID int =0
,@CreatedOrModifiedBy INT=0
	,@CompanyID TINYINT=NULL	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			Delete FROM RolePermission 
				where PermissionID=@PermissionID
					and RoleID=@RoleID

					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID,ExistingID)
					SELECT 'RolePermission','Delete Role Permission',@RoleID,@CreatedOrModifiedBy,GETDATE(),@CompanyID,@PermissionID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


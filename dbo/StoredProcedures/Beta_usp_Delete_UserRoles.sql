

CREATE PROCEDURE [Beta_usp_Delete_UserRoles]
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method
-- =============================================
@UserID INT = 0	
,@RoleID INT = 0
,@CompanyID TINYINT = NULL
,@CreatedOrModifiedBy INT = 0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			Delete FROM UserRoles 
				where UserID=@UserID
					and RoleID=@RoleID

					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID,ExistingID)
					SELECT 'UserRoles','Delete Secondary Roles',@UserID,@CreatedOrModifiedBy,GETDATE(),@CompanyID,@RoleID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


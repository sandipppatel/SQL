

CREATE PROCEDURE [Beta_usp_GetAll_UserRoles]
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method
-- =============================================
@UserID int =0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT PS.UserID
			,PS.RoleID
			,RM.RoleName
		FROM UserRoles PS WITH (NOLOCK)			
			inner join RoleMaster RM WITH (NOLOCK)	
				on RM.RoleID=PS.RoleID
		WHERE PS.UserID=@UserID
			ORDER BY PS.UserID
				ASC 
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


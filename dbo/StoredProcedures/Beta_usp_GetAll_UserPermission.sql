

CREATE PROCEDURE [Beta_usp_GetAll_UserPermission]
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method
-- =============================================
@ID int =0
,@Flag int =1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF @Flag=1
			begin
				SELECT PS.PermissionID
					,PermissionDescription			
					,RP.UserID
					,UM.DisplayUserName
				FROM Permission PS WITH (NOLOCK)			
					inner join UserPermission RP WITH (NOLOCK)	
						on rp.PermissionID=ps.PermissionID
					inner join UserMaster UM WITH (NOLOCK)	
						on UM.UserID=RP.UserID
				WHERE RP.UserID=@ID
					ORDER BY PS.PermissionDescription
						ASC 
			END		
		ELSe IF @Flag=2
			begin
				SELECT PS.PermissionID
					,PermissionDescription			
					,RP.UserID
					,UM.DisplayUserName
				FROM Permission PS WITH (NOLOCK)			
					inner join UserPermission RP WITH (NOLOCK)	
						on rp.PermissionID=ps.PermissionID
					inner join UserMaster UM WITH (NOLOCK)	
						on UM.UserID=RP.UserID
				WHERE RP.PermissionID=@ID
					ORDER BY PS.PermissionDescription
						ASC 
			END		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


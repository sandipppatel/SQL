

CREATE PROCEDURE [dbo].[Beta_usp_Get_UserPermission]
	-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method

--Srno.			UpdatedBy				UpdatedDate				Comments
--1.			Brijesh					29/05/2025				Consider usermaster.roleid id there is not records exists in userrole table
-- =============================================
 -- Parameters for Permission table
	@UserID Int=0
	,@RoleID int=0
	,@PermissionName Varchar(100)=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DECLARE @IsPermissionGranted BIT=0
		DECLARE @PermissionID INT=0

		SELECT @PermissionID=P.PermissionID	
				FROM RolePermission RP WITH (NOLOCK)
				INNER JOIN Permission P WITH (NOLOCK) ON P.PermissionID=RP.PermissionID
				INNER JOIN (
			    SELECT ISNULL(UR.RoleID, UM.RoleID) AS RoleID
			    FROM UserMaster UM WITH (NOLOCK)
			    LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = UM.UserID
			    WHERE UM.UserID = @UserID
				) AS DerivedRoles ON DerivedRoles.RoleID = RP.RoleID 
			WHERE PermissionDescription=@PermissionName;

		--if user role dont have any permission then check it to user permission
		IF @PermissionID=0
			BEGIN
				SELECT @PermissionID=P.PermissionID	
					FROM UserPermission UP WITH (NOLOCK)
						INNER JOIN Permission P WITH (NOLOCK)
							ON P.PermissionID=UP.PermissionID
					WHERE UserID= @UserID AND PermissionDescription=@PermissionName		
			END
	select @PermissionID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO


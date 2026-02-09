
CREATE PROCEDURE [Usp_Get_UserMaster_Setting]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 13-09-2016
	-- Description	: Get User Record for check api access and if user is  deactivate 
	--Parameters	: Exec [Usp_Get_UserMaster_Setting]
	-- =============================================
	@UserID INT = 0
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT	UM.UserID
			,UM.RoleID
			,UM.IsActive
			,um.IsRemote
			,UM.DisplayUserName
			,UserAPI.Monster
			,UserAPI.CareerBuilder
		FROM UserMaster UM WITH (NOLOCK)
			INNER JOIN RoleMaster RM WITH (NOLOCK) ON RM.RoleID=UM.RoleID
			LEFT JOIN 
			(
			select userID,
			convert(bit,min(case when ApiPortalID = 1 then convert(int,IsAccess) end)) Monster,
			convert(bit,min(case when ApiPortalID = 2 then convert(int,IsAccess) end)) CareerBuilder
			from UserApiAccess where userID=@UserID
			group by UserID
			) UserAPI on UserAPI.UserID=um.UserID
			
		WHERE um.UserID=@UserID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


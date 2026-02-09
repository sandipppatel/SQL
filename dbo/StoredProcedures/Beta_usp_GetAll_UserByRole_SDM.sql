
CREATE PROCEDURE [Beta_usp_GetAll_UserByRole_SDM]
/*
Author		: Haresh 
Updated NO  : 03/10/2017
Description : Retrive the [Beta_usp_GetAll_UserByRole_SDM]
*/
	@CompanyID TINYINT=NULL
	,@RoleID INT=NULL		
AS
BEGIN
	BEGIN TRY

	IF @RoleID=0
		BEGIN
			SET @RoleID=NULL
		END
	
	--Declare @UserRoleID INT=0
	--select @UserRoleID=RoleID from UserMaster WITH (NOLOCK)  where UserID=@UserID
	--IF @UserRoleID not in (8,35,36,10,31,32,37,14,13)--not in SA,Recruiter and TL then all user
	--	BEGIN
	--		SET @ClientAccountTypeID=NULL
	--	END

	
	
	SELECT DISTINCT UM.UserID,DisplayUserName,UM.RoleID,RM.RoleName 
		FROM UserMaster UM WITH (NOLOCK) 
			INNER JOIN UserCompanyTxn uct WITH (NOLOCK) 
				ON um.UserID=uct.UserID 			
			INNER JOIN RoleMaster RM WITH (NOLOCK) 
				ON RM.RoleID=UM.RoleID
		WHERE uct.CompanyID= @CompanyID
			AND UM.RoleID IN(6,11,12,28,30)--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
			
			AND um.IsActive=1
			AND uct.IsActive=1
		ORDER BY DisplayUserName ASC
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


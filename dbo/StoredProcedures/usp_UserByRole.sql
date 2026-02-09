CREATE PROCEDURE [usp_UserByRole]
/*
Author		: Haresh 
Updated NO  : 18/11/2015
Description : Retrive the [usp_UserByRole]
-- EXEC usp_UserByRole @RoleID=50, @ClientAccountTypeID=1
*/
	@CompanyID TINYINT = 0,
	@RoleID int=NULL,
	@ClientAccountTypeID int=NULL
AS
BEGIN
	BEGIN TRY

	IF @RoleID=0
		set @RoleID=null
	
	IF @ClientAccountTypeID=0
		SET @ClientAccountTypeID=null
	
	SELECT DISTINCT
		UM.UserID,
		DisplayUserName,
		UM.RoleID,
		RM.RoleName 
	FROM UserMaster UM WITH (NOLOCK) 
	INNER JOIN UserCompanyTxn uct WITH (NOLOCK) 
		ON um.UserID=uct.UserID 
	INNER JOIN RoleMaster RM WITH (NOLOCK) 
		ON RM.RoleID=UM.RoleID
	WHERE UM.RoleID =ISNULL(@RoleID,UM.RoleID)
		and uct.ClientAccountTypeID=isnull(@ClientAccountTypeID,uct.ClientAccountTypeID)
		and um.IsActive=1
		and uct.IsActive=1
	ORDER BY DisplayUserName ASC		
				
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


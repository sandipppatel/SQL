 

CREATE PROCEDURE [Beta_usp_GetAllFromEmailMaster]
/*
Author		: SWETA  
Updated NO  : 10/1/2019
Description : Retrive the [usp_FromEmailMasterGetAll] 
EXEC Beta_usp_GetAllFromEmailMaster 1,1,7,7
DECLARE	 
*/
     @CompanyID INT = 1
	,@ClientAccountTypeID INT = 1
	,@RoleID int =0,
	@UserID int =0
AS
BEGIN
DECLARE @IsRangamcares INT=0;

	BEGIN TRY

		SET @IsRangamcares=(Select Count(1) from [dbo].[Permission] where PermissionID in (
		 (SELECT PermissionID FROM [dbo].[RolePermission] WITH (NOLOCK) WHERE RoleID in (Select RoleID from  UserRoles where UserID=@UserID)
		  UNION Select PermissionID From UserPermission Where UserID=@UserID)
		 )
		 And PermissionDescription ='Communication-IsRangamCares'
		)
		  


		SELECT FromEmailID,Email, UserID FROM FromEmailMaster WITH (NOLOCK)
		    WHERE ClientAccountTypeID=@ClientAccountTypeID
		    AND UserID IS NULL
		    AND CompanyServerID in(select CompanyServerID from CompanyMaster with (nolock) where CompanyID=@CompanyID)
		    AND IsActive=1
		    AND((Email<>'hr@rangam.com')		
		    OR(@RoleID in(1,5,17) and Email='hr@rangam.com'))
			    AND((Email<>'rangamcares@rangam.com')		
		    OR (@IsRangamcares > 0 and Email='rangamcares@rangam.com'))

		UNION ALL

		SELECT FromEmailID,Email, UserID FROM FromEmailMaster with (NOLOCK)
		    WHERE ClientAccountTypeID=@ClientAccountTypeID
		    and UserID =@UserID
		    and CompanyServerID in(SELECT CompanyServerID FROM CompanyMaster WITH (NOLOCK) WHERE CompanyID=@CompanyID)
		    and IsActive=1
				
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END;

GO


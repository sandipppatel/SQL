


CREATE PROCEDURE [Beta_usp_FromEmailMasterGetAll]
/*
Author		: Haresh 
Updated NO  : 10/09/2015
Description : Retrive the [usp_FromEmailMasterGetAll] 
*/
	 @CompanyID INT = null
	,@ClientAccountTypeID INT = null
	,@RoleID int =NULL
AS
BEGIN
	BEGIN TRY

		select FromEmailID,Email from FromEmailMaster with (nolock)
		where ClientAccountTypeID=@ClientAccountTypeID
		and UserID is null
		and CompanyServerID in(select CompanyServerID from CompanyMaster with (nolock) where CompanyID=1)
		and IsActive=1
		and(Email<>'hr@rangam.com') 
		or( (@RoleID in(1,5,17) and Email='hr@rangam.com'))
				
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


CREATE PROCEDURE [Usp_Service_EmailToVendor]
/*
Author		:	Haresh
Updated On  :	12/12/2016
Description :	Usp_Service_EmailToVendor
Parameters	:   Exec [Usp_Service_EmailToVendor] 
*/	
AS
BEGIN
	BEGIN TRY
	
		SET NOCOUNT ON
		DECLARE @FirstRec INT

		--SELECT @FirstRec = (@PageNo - 1) * @PageSize
		Select  EV.EmailToVendorID
				FROM  EmailToVendor EV WITH(NOLOCK)
				left join EmailNotificationToVendor en WITH(NOLOCK) on en.EmailToVendorID=EV.EmailToVendorID
				WHERE eN.IsEmailSent=0
				Order By (Select NULL)
				OFFSET 0 ROWS FETCH NEXT 10 ROWS ONLY
				OPTION(RECOMPILE);

		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


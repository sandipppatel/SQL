
CREATE PROCEDURE [usp_GetAll_QBTClient]
/*
Author		: Shailesh
Updated NO  : 22/11/2016
Description : Retrive the [usp_GetAll_QBTClient] 
*/

AS
BEGIN
	BEGIN TRY		
		
		--SELECT ClientID,ClientName FROM ClientMaster WITH (NOLOCK) 
		--WHERE ClientAccountTypeID = 1 
		--		AND IsActive=1 
		--		AND ClientID <> 110
		--		--AND Weekend IS NOT NULL 
		--		AND ShortName IS NOT NULL
		--ORDER BY ClientName

		Select  FinanceClientID AS ClientID,ClientName FROM FinanceClientMaster WITH (NOLOCK) 
		  Where IsActive=1 
		  ORDER BY ClientName
				
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


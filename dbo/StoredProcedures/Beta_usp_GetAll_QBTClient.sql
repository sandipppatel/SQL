


CREATE PROCEDURE [Beta_usp_GetAll_QBTClient]
/*
Author		: Shailesh
Updated NO  : 22/11/2016
Description : Retrive the [usp_GetAll_QBTClient] 
*/

AS
BEGIN
	BEGIN TRY		
		
		SELECT ClientID,ClientName FROM ClientMaster WITH (NOLOCK) 
		WHERE ClientAccountTypeID =1 and IsActive=1 AND ClientID <> 110
		ORDER BY ClientName		
				
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


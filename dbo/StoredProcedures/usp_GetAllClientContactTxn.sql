


CREATE PROCEDURE [usp_GetAllClientContactTxn]
/*
Author		: Sandip Patel.
Updated NO  : 05/01/2016
Description : Retrive the VMS Manager list from ClientContactTxn
*/
@ClientID int = 0
AS
BEGIN
	BEGIN TRY

		IF (@ClientID is not null and @ClientID <> 0)
			BEGIN
				SELECT ClientContactTxnID, ClientContactName 
				FROM ClientContactTxn WITH (NOLOCK) 
				WHERE ClientID = @ClientID AND IsActive = 1
				ORDER BY ClientContactName
				OPTION (RECOMPILE);			
			END
				
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


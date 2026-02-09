CREATE PROCEDURE [usp_ClientMasterGetAll]
/*
Author		: Haresh 
Updated NO  : 10/09/2015
Description : Retrive the [usp_ClientMasterGetAll] 
*/
	@ClientAccountTypeID int=NULL
AS
BEGIN
	BEGIN TRY

		if @ClientAccountTypeID=0
		BEGIN
			set @ClientAccountTypeID=null
		END
		
		select ClientID,ClientName from ClientMaster with (nolock) 
		where ClientAccountTypeID =isnull(@ClientAccountTypeID,ClientAccountTypeID) and IsActive=1
		order by ClientName		
				
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


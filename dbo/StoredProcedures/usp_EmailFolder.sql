
CREATE PROCEDURE [usp_EmailFolder]
/*
Author		: Haresh 
Updated NO  : 10/09/2015
Description : Retrive the EmailFolder 
*/
	
AS
BEGIN
	BEGIN TRY

		select EmailFolderID,EmailFolderName,DisplayOrderOnScreen 
		from EmailFolderMaster with (nolock) 
		where DisplayOrderOnScreen<=7 OR EmailFolderID IN (4,16,21,25,51,52)
		order by DisplayOrderOnScreen asc
				
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


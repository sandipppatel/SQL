


CREATE PROCEDURE [usp_EmailMoveToFolder] 
/*
Author		: Nehal and Haresh and Nikita
Updated NO  : 19/08/2015
Description : Retrive the Emils 
Parameters	: usp_EmailMoveToFolder 1,45
*/
	@EmailReceiveFromSvcIDs varchar(2000),
    @EmailFolderID int
AS       
BEGIN          
	BEGIN TRY
	--SET @EmailReceiveFromSvcIDs = LEFT(@EmailReceiveFromSvcIDs, LEN(@EmailReceiveFromSvcIDs) - 1)
		UPDATE	EmailReceiveFromSvcMaster
			SET EmailFolderID=@EmailFolderID
			WHERE EmailReceiveFromSvcID 
					IN (
						SELECT Item
						FROM dbo.DelimitedSplit8K(@EmailReceiveFromSvcIDs, ',')
						where Item<>''
						)

		select 1 as success
		
		SET ROWCOUNT 0
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH		
END

GO


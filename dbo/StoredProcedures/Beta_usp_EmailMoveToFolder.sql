



CREATE PROCEDURE [Beta_usp_EmailMoveToFolder] 
/*
Author		: Sweta Rana
CREATED ON  : 7-1-2018
Description : Move Emails Folder
Parameters	: Beta_usp_EmailMoveToFolder 1,45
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
						SELECT SPL.Data
						FROM dbo.Split(@EmailReceiveFromSvcIDs, ',') SPL
						where SPL.Data<>''
						)

		select 1 as success
		
		SET ROWCOUNT 0
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH		
END

GO


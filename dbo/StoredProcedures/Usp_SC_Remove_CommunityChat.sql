
CREATE PROCEDURE[Usp_SC_Remove_CommunityChat]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 18-01-2023
-- Description:	Remove Community Chat
-- EXEC Usp_SC_Remove_CommunityChat 1
-- =============================================
@CommunityChatID AS INT = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 DELETE FROM CommunityChat WHERE CommunityChatID = @CommunityChatID;

		 SELECT @CommunityChatID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO


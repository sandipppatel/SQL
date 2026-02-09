
/*
-- =============================================
	--Author		: Prem
	--Created On	: 6/09/2025
	-- Description	: To get last updated sync time
	--Parameters	: EXEC USP_SC_GetMailBoxSyncStatus_PA 'Email'
	-- =============================================
*/
CREATE PROCEDURE [dbo].[USP_SC_GetMailBoxSyncStatus_PA]
	-- Add the parameters for the stored procedure here
	@SyncType Varchar(50) 
	
AS
BEGIN
	SET NOCOUNT ON;

 
	SELECT SyncStatusID,SyncItemType,LastSyncDateTime,LastSyncDateTime_Text 
	FROM MailBoxSyncStatus WHERE SyncItemType = @SyncType
END

GO


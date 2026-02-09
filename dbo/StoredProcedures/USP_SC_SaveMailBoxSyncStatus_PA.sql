/*
-- =============================================
-- Author:		Prem
-- Create date: 21/04/2025
-- Description:	To save last synce status of Ticket Automation
-- Parameters	: EXEC [USP_SC_SaveMailBoxSyncStatus_PA]
   @SyncStatusID = 1, -- Record id
    @LastSyncDateTime_Text = '2025-05-14T02:30:00.7732441Z';
-- =============================================
*/
CREATE PROCEDURE [dbo].[USP_SC_SaveMailBoxSyncStatus_PA]
    @SyncStatusID           INT,
    @LastSyncDateTime_Text  VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
	    
    UPDATE MailBoxSyncStatus
    SET 
        LastSyncDateTime_Text = @LastSyncDateTime_Text,
        LastSyncDateTime = GETDATE()
    WHERE SyncStatusID = @SyncStatusID;
END;

GO


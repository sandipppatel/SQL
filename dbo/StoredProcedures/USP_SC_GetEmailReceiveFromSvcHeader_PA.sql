
/*
-- =============================================
-- Author:		Prem
-- Create date: 21/04/2025
-- Description:	To get the email header listh which are yet to be synced
-- Parameters	: EXEC [USP_SC_GetEmailReceiveFromSvcHeader_PA]
  
-- =============================================
*/
CREATE PROCEDURE [dbo].[USP_SC_GetEmailReceiveFromSvcHeader_PA]
AS
BEGIN
    SELECT 
	UM.UserID as UserID,
	UM.UserEmail as UserEmail,
        EH.EmailReceiveFromSvcHeaderID,
        EH.InternalExchangeMessageID,
        EH.MessageID,
        EH.Synced,
        EH.SyncedOn,
        EH.ErrorText,
        EH.AcceptingMailboxId,
        EH.HasAttachments,
        EH.EmailRecordCreatedOn,
        EH.CreatedOn,
        EH.EmailReceiveFromSvcID,
        EH.RequestID
    FROM EmailReceiveFromSvcHeader EH WITH (NOLOCK)
	  INNER JOIN [dbo].[UserEmailSyncTxn] UT WITH (NOLOCK) 
	  ON UT.AzureUserID = EH.AcceptingMailboxId
	 INNER JOIN  UserMaster UM WITH (NOLOCK)
	    ON UM.UserID = UT.UserID
    WHERE ISNULL(Synced, 0) = 0 and IsNULL(SourceID,0) = 2;
END;

GO


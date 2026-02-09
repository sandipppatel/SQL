

CREATE PROCEDURE [usp_CampaignService_GetEmailToCampaignSend]
-- =============================================
-- Author:		Bhavesh Rabari
-- Create date: 08 January 2021
-- Description:get Email to email campaign sent email record by Id
-- Parameters	:	Exec [usp_CampaignService_GetEmailToCampaignSend] 20
-- Add the parameters for the stored procedure here	
-- =============================================
@CampaignEmailSentID INT=0
    
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	

		SELECT 
		ESM.CampaignEmailSentID,
		ESM.CampaignSentTxnID, 
		ESM.CampaignContactID, 
		ESM.SentDate, 
		ESM.SentBy, 
		ESM.IsSent,
		SM.SenderName AS DisplayName,
		ESM.CampaignEmailSentID,
		ESM.EmailTo, 
		ESM.EmailSubject, 
		ESM.EmailBody,
		sm.SenderEmail as EmailFrom,
		sm.SenderEmail as UserName,
		sm.Password,
		smt.ServerName,
		smt.PortNumber as Port,
		smt.IsSSLRequired,
		sm.SenderEmail as Email
		FROM Replica_CampaignEmailSentMaster ESM WITH(NOLOCK)
		LEFT JOIN Replica_CampaignSentTxn CST WITH(NOLOCK) ON ESM.CampaignSentTxnID = CST.CampaignSentTxnID
		LEFT JOIN CampaignMaster CM  WITH(NOLOCK) ON CST.CampaignID= CM.CampaignID 
		LEFT JOIN SenderMaster SM WITH(NOLOCK) ON CM.SenderID =SM.SenderID
		LEFT JOIN SMTPMaster SMT WITH(NOLOCK) ON SM.SMTPID = SMT.SMTPID
		WHERE ESM.IsSent=0 and ESM.CampaignEmailSentID=@CampaignEmailSentID
		
		SELECT CAT.* FROM CampaignAttachmentTxn CAT WITH(NOLOCK)
		INNER JOIN CampaignMaster CM WITH(NOLOCK) ON CM.CampaignID= CAT.CampaignID
		INNER JOIN Replica_CampaignSentTxn CST WITH(NOLOCK) ON CST.CampaignID=CM.CampaignID
		INNER JOIN Replica_CampaignEmailSentMaster CES WITH(NOLOCK) ON CES.CampaignSentTxnID=CST.CampaignSentTxnID
		WHERE CES.CampaignEmailSentID=@CampaignEmailSentID and CAT.IsActive=1
				
	
	END TRY       
	  BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO


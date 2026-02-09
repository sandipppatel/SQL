CREATE PROCEDURE [Usp_CampaignService_EmailSend]
/*
Author		:	Bhavesh Rabari
Updated On  :	07 January 2021
Description :	Search Email ID Wise Email Send...........
Parameters	:   Exec [Usp_CampaignService_EmailSend] 1
*/
	@Flag TINYINT = 0	
AS
BEGIN
	BEGIN TRY
	
		SET NOCOUNT ON
		Select EC.CampaignEmailSentID
				FROM  Replica_CampaignEmailSentMaster EC WITH(NOLOCK)
				WHERE  EC.CampaignEmailSentID % 10 = @Flag and ec.IsSent=0
			 ORDER BY  1 ASC
			OFFSET 0 ROWS FETCH NEXT 10 ROWS ONLY
			OPTION (RECOMPILE);
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


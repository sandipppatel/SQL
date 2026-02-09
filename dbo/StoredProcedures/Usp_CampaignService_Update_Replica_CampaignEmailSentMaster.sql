CREATE PROCEDURE [Usp_CampaignService_Update_Replica_CampaignEmailSentMaster]
	-- =============================================
	-- Author: BHAVESH RABARI
	-- Create date	: 08 JANUARY 2021
	-- Description	: UPDATE EMAIL SENT RECORD ONCE EMAIL SEND SUCCESSFULLY.
	--Parameters	: Exec [Usp_CampaignService_Update_Replica_CampaignEmailSentMaster] 2
	-- =============================================
	@CampaignEmailSentID INT = 0
AS
BEGIN
	BEGIN TRY
			UPDATE Replica_CampaignEmailSentMaster 
			SET 
			[IsSent] = 1
			WHERE CampaignEmailSentID=@CampaignEmailSentID	
			
			DECLARE @CampaignID INT = 0, @RemainingEmails INT = 0, @CampaignSentTxnID INT = 0;
			
			SELECT @CampaignID = CampaignID, @CampaignSentTxnID = CST.CampaignSentTxnID FROM Replica_CampaignEmailSentMaster RCES WITH (NOLOCK) 
			INNER JOIN CampaignSentTxn CST WITH (NOLOCK) ON CST.CampaignSentTxnID = RCES.CampaignSentTxnID 

			select @RemainingEmails = COUNT(1) FROM Replica_CampaignEmailSentMaster WITH (NOLOCK) WHERE CampaignSentTxnID = @CampaignSentTxnID AND IsSent = 0
						
			IF(@RemainingEmails = 0)
			BEGIN
				UPDATE Replica_CampaignSentTxn
				SET 
				[IsProcessed] = 1,
				[ModifiedDate] = GETDATE(),
				[ModifiedBy] = 55
				WHERE CampaignSentTxnID = @CampaignSentTxnID

				UPDATE CamapignScheduleTxnForService 
				SET 
				[IsProcessed] = 2,
				[ModifiedDate] = GETDATE(),
				[ModifiedBy] = 55
				WHERE CampaignID = @CampaignID

				
			INSERT INTO [dbo].[CampaignStatusLog]
			           ([CampaignID]
			           ,[CampaignStatusID]
			           ,[ModifiedDate]
			           ,[ModifiedBy])
			     VALUES
			           (@CampaignID
			           ,4
			           ,GETDATE()
			           ,55)

			INSERT INTO [dbo].[CampaignActivityLog]
							([CampaignID],
							[CampaignStatusID],
							[ModifiedDate],
							[ModifiedBy]
							)
							VALUES
							(@CampaignID,
							 4,
                             GETDATE(),
							 55
							);

			END

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO



CREATE PROCEDURE [Usp_SC_IU_OfferByCandidateTxn]
--=================================================  
-- Author  : Haresh Kyada  
-- Created On : 19 AUG 2022  
-- Description : Insert or update offer accepted by candidate  


-- Revised History:  
--  Name : Sunil Patel  
-- Date : 7th Sept 2022  
-- DESC : Removed Rollback TRAN   

--=================================================  
@OfferReceivedID INT = 0
, @OfferDecisionID INT = 0
, @Comment VARCHAR(500) = NULL
, @UserID INT = 0
, @CompanyID INT = 1
AS
BEGIN
	BEGIN TRY

		DECLARE @MultipleSelectionID INT = 0;
		SET @MultipleSelectionID = (SELECT
				MultipleSelectionId
			FROM OfferReceivedTXN
			WHERE OfferReceivedID = @OfferReceivedID)


		IF NOT EXISTS (SELECT
					1
				FROM OfferByCandidateTxn oTxn WITH (NOLOCK)
				WHERE OfferReceivedID = @OfferReceivedID)
		BEGIN
			INSERT INTO OfferByCandidateTxn (OfferReceivedID, OfferDecisionID, Comment, CreatedDate, CompanyID)
				VALUES (@OfferReceivedID, @OfferDecisionID, @Comment, GETDATE(),  @CompanyID)
		END
		ELSE
		BEGIN
			UPDATE OfferByCandidateTxn
			SET OfferDecisionID = @OfferDecisionID
			   ,Comment = @Comment
			   ,CreatedDate = GETDATE()
			WHERE OfferReceivedID = @OfferReceivedID
		END

		IF (@OfferDecisionID = 1)
		BEGIN
			EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID
													,'Pending'
													,@UserID
													,@Comment;
		END
		ELSE
		IF (@OfferDecisionID = 2)
		BEGIN
			EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID
													,'Offer Accepted'
													,@UserID
													,@Comment;
		END
		ELSE
		IF (@OfferDecisionID = 3)
		BEGIN
			EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID
													,'Offer Declined'
													,@UserID
													,@Comment;
		END

		SELECT
			@OfferReceivedID AS OfferReceivedID

		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END;

GO


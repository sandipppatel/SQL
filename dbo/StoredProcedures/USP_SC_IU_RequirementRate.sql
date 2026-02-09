

CREATE PROCEDURE [USP_SC_IU_RequirementRate]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th April 2022
-- Description: Insert/update RequirementRate
-- Parameters	:	Exec [USP_SC_IU_RequirementRate]  35.00,30.00,1, 28316
-- =============================================

-- Add the parameters for the stored procedure here		
@BillRateFromClient NUMERIC(9, 2) = 0.0,
--@PayRateToCandidate NUMERIC(9, 2) = 0.0,
@PayRateTypeID INT = 0,
@RequirementID INT = 0,
@BillRateFromClientCurrencyID AS INT = NULL,
@PayRateToCandidateCurrencyID AS INT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF @PayRateTypeID <> 0
		BEGIN
			IF NOT EXISTS (SELECT
						1
					FROM RequirementRate WITH (NOLOCK)
					WHERE RequirementID = @RequirementID)
			BEGIN
				INSERT INTO [dbo].[RequirementRate] ([BillRateFromClient]
				--, [PayRateToCandidate]
				, [PayRateTypeID]
				, [RequirementID]
				, [BillRateFromClientCurrencyID]
				, [PayRateToCandidateCurrencyID]
				)
					VALUES (@BillRateFromClient,
					 --@PayRateToCandidate, 
					 @PayRateTypeID,
					  @RequirementID,
					   @BillRateFromClientCurrencyID,
					    @PayRateToCandidateCurrencyID
					   )					
			END
			ELSE
			BEGIN
				UPDATE RequirementRate
				SET BillRateFromClient = @BillRateFromClient
				   --,PayRateToCandidate = @PayRateToCandidate
				   ,PayRateTypeID = @PayRateTypeID
				   ,BillRateFromClientCurrencyID = @BillRateFromClientCurrencyID
				   ,PayRateToCandidateCurrencyID = @PayRateToCandidateCurrencyID
				WHERE RequirementID = @RequirementID
			END
		END

	--Select @RequirementID     

	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


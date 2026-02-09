-- =============================================
-- Author:		Sandip Patel
-- Create date: 04-11-2015
-- Description: Insert/update RequirementRate
-- Parameters	:	Exec [usp_IU_RequirementRate]  35.00,30.00,1, 28316
-- =============================================
CREATE PROCEDURE [Usp_IU_RequirementRate]
	-- Add the parameters for the stored procedure here		
		@BillRateFromClient	numeric(9, 2) = 0.0 ,
		@PayRateToCandidate	numeric(9, 2) = 0.0 ,
		@PayRateTypeID int = 0,
        @RequirementID int = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	if @PayRateTypeID <>0
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM RequirementRate  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementRate 
				   (BillRateFromClient, PayRateToCandidate , PayRateTypeID
				   ,RequirementID)
				VALUES
				   (@BillRateFromClient, @PayRateToCandidate , @PayRateTypeID
				   ,@RequirementID)
		END
		ELSE
		BEGIN
			UPDATE RequirementRate  SET BillRateFromClient = @BillRateFromClient, 
					PayRateToCandidate = @PayRateToCandidate, PayRateTypeID = @PayRateTypeID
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


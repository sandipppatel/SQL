
CREATE PROCEDURE [Beta_usp_IU_RequirementRate]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017

-- Description: Insert/update RequirementRate
-- Parameters	:	Exec [usp_IU_RequirementRate]  35.00,30.00,1, 28316
-- =============================================
	-- Add the parameters for the stored procedure here		
		@BillRateFromClient	numeric(9, 2) = 0.0 ,
		@PayRateToCandidate	numeric(9, 2) = 0.0 ,
		@PayRateTypeID int = 0,
        @RequirementID int = 0,
		@CompanyID TINYINT=NULL
		,@MinPayRate decimal(9,2)  = 0
		,@MaxPayRate decimal(9,2)  = 0
		,@PayRateComments VARCHAR(250)=NULL
		--,@Commission	int  = 0 	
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
				   ,RequirementID,CompanyID,MinPayRate,MaxPayRate,PayRateComments )
				VALUES
				   (@BillRateFromClient, @PayRateToCandidate , @PayRateTypeID
				   ,@RequirementID,@CompanyID,@MinPayRate,@MaxPayRate,@PayRateComments)
		END
		ELSE
		BEGIN
			UPDATE RequirementRate  SET BillRateFromClient = @BillRateFromClient, 
					PayRateToCandidate = @PayRateToCandidate, PayRateTypeID = @PayRateTypeID,
					MinPayRate=@MinPayRate,MaxPayRate=@MaxPayRate,PayRateComments=@PayRateComments,CompanyID=@CompanyID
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


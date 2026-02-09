CREATE PROCEDURE [Beta_usp_IU_CandidateProfessionalSummaryDetails]
-- =============================================
-- Author : Sweta Rana
-- Create date	: 27/5/2020
-- Description	: Insert/Update Candidate Professional summary details
-- Parameters	: Exec [Beta_usp_IU_CandidateProfessionalSummaryDetails]
-- =============================================
		@CandidateProfessionalSummaryDetailsID int = 0        	
		,@ResumeSummary varchar(max)=null	
		,@ExecutiveSummary varchar(max)=null
		,@ManagementSummary varchar(max)=null		
		,@CandidateID	INT=0
		,@UserID INT=0
		,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT=0;
	IF(@CandidateProfessionalSummaryDetailsID =0)
	BEGIN
			IF NOT EXISTS (SELECT 1 FROM CandidateProfessionalSummaryDetails WITH (NOLOCK) WHERE CandidateID= @CandidateID)
 				BEGIN
					INSERT INTO [dbo].[CandidateProfessionalSummaryDetails]
           (
           [ResumeSummary]
           ,[ExecutiveSummary]
           ,[ManagementSummary]
           ,[CandidateID]
           ,[UserID]
           ,[CreatedOrModifiedDate]
           ,[CompanyID])
		 Values
		 (
		  @ResumeSummary,
		  @ExecutiveSummary,
		  @ManagementSummary,
		  @CandidateID,
		  @UserID,
		  GETDATE(),
		  @CompanyID
		 )
				    SET @ID=IDENT_CURRENT('CandidateProfessionalSummaryDetails')
				END
		  END
			ELSE
				BEGIN
					UPDATE [dbo].[CandidateProfessionalSummaryDetails]
   SET 
	  [ResumeSummary] = @ResumeSummary
      ,[ExecutiveSummary] = @ExecutiveSummary
      ,[ManagementSummary] = @ManagementSummary
	 ,[CreatedOrModifiedDate]=GETDATE()
 WHERE CandidateID=@CandidateID
				
				SET @ID=@CandidateProfessionalSummaryDetailsID;
				END
		
		SELECT @ID	
			
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO


-- =============================================
-- Author		: Sandip Patel
-- Create date	: 04-11-2015
-- Description	: Insert/update RequirementInterviewDates
-- Parameters	:	Exec [usp_IU_RequirementInterviewDates]  '2015-11-01', NULL, 28316
-- =============================================
CREATE PROCEDURE [Usp_IU_RequirementInterviewDates]
	-- Add the parameters for the stored procedure here		
		@InterviewStartDate DATETIME = NULL,
		@InterviewEndDate DATETIME = NULL,
        @RequirementID INT = 0 
	 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	If (@InterviewStartDate is not null)
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM RequirementInterviewDates WITH (NOLOCK) WHERE RequirementID = @RequirementID )
 		BEGIN
		INSERT INTO  RequirementInterviewDates
			   (InterviewStartDate, InterviewEndDate
			   ,RequirementID)
			VALUES
			   (@InterviewStartDate, @InterviewEndDate
			   ,@RequirementID)
		END
		ELSE
		BEGIN
			UPDATE RequirementInterviewDates  SET InterviewStartDate = @InterviewStartDate, InterviewEndDate = @InterviewEndDate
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


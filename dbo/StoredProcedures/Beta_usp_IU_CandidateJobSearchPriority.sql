

CREATE PROCEDURE [Beta_usp_IU_CandidateJobSearchPriority]
-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Description	: Insert/update JobSearchPriority
	-- Parameters	: Exec [usp_IU_CandidateJobSearchPriority] 1,360596
-- =============================================
-- Add the parameters for the stored procedure here		
@JobSearchPriorityID int=0
,@CandidateID int =0
,@CompanyID TINYINT=NULL	
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;

	IF(@JobSearchPriorityID <>0)		
		BEGIN
			IF(NOT EXISTS(SELECT 1 FROM [CandidateJobSearchPriority] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
				BEGIN
					INSERT INTO [dbo].[CandidateJobSearchPriority]
						(JobSearchPriorityID
						,CandidateID
						,CompanyID 
						)  
					VALUES 
						(@JobSearchPriorityID
						,@CandidateID
						,@CompanyID 
						) 
				END
			ELSE
				BEGIN
					UPDATE  [dbo].[CandidateJobSearchPriority] 
							SET JobSearchPriorityID=@JobSearchPriorityID          
								,CompanyID=@CompanyID
						WHERE CandidateID=@CandidateID 	
				END
		END
	--update
	ELSE
		BEGIN
			DELETE [dbo].[CandidateJobSearchPriority] 
				WHERE CandidateID=@CandidateID 
		END		
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
		SELECT 0
	END CATCH;
END

GO


CREATE PROCEDURE [usp_IU_JobSearchPriority]
-- =============================================
-- Author		: Nikita
-- Create date	: 06-10-2015
-- Description	: Insert/update JobSearchPriority
-- 	Parameters	: Exec [usp_IU_JobSearchPriority] 1,360596
-- =============================================
-- Add the parameters for the stored procedure here		
       @JobSearchPriorityID int=0
	  --,@CandidateJobSearchPriorityID int=0
	  ,@CandidateID int =0	
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	
	if(@CandidateID!=0)
	begin
	if(NOT EXISTS(SELECT 1 FROM [CandidateJobSearchPriority] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
		begin
			if(@JobSearchPriorityID!=0)		
				--insert
				begin
					INSERT INTO [dbo].[CandidateJobSearchPriority]
									( 
									   JobSearchPriorityID
									   ,CandidateID
									)  
								VALUES 
									(            
									   @JobSearchPriorityID
									  ,@CandidateID
									) 
				end
		end
	--update
	else
		begin
			if(@JobSearchPriorityID!=0)	
				begin
					Update  [dbo].[CandidateJobSearchPriority] 
							SET 
							 JobSearchPriorityID=@JobSearchPriorityID          
						where CandidateID=@CandidateID 	
					
				end
			else
				begin
					Delete [dbo].[CandidateJobSearchPriority] 
						where CandidateID=@CandidateID 
				end
		end
	
	end
	
     
	END TRY       
		BEGIN CATCH
			EXEC dbo.uspErrorHandling 
			SELECT 0
		END CATCH;
END

GO


-- =============================================
-- Author		: Nikita
-- Create date	: 07-1-2016
-- Description	: Insert/update/delete - return list of CandidateTestResult for Candidate
-- Parameters	:	
/*
EXEC	 [dbo].[usp_IU_CandidateTestResult]
		@CandidateTestID = 914,
		@TestResult = N'<p>test</p>',
		@Rating = N'3',
		@Comment = N'test',
		@CandidateID = 7


*/
-- =============================================
CREATE PROCEDURE [usp_IU_CandidateTestResult]
	-- Add the parameters for the stored procedure here		
	   @CandidateTestID int=0
	   ,@TestResult varchar(max)=null
	   ,@Rating varchar(50)=null
	   ,@Comment varchar(max)=null
	   ,@CandidateID int=0
AS
BEGIN
	BEGIN TRY

	SET NOCOUNT ON;
 
	
	if(@CandidateID <> 0 AND @TestResult IS NOT NULL)
		begin				--add [CandidateTestResult] for new TestResult
			if NOT EXISTS (SELECT 1 FROM CandidateTestResult WITH (NOLOCK) WHERE CandidateTestID=@CandidateTestID)
				begin		
					INSERT INTO [dbo].CandidateTestResult
					( 
					  TestResult
					 ,Rating
					 ,Comment
					 ,CandidateID
					)  
				VALUES 
					(            
					   @TestResult
					  ,@Rating
					  ,@Comment
					  ,@CandidateID
					) 
					 				
				END
			ELSE
				BEGIN
					--update [CandidateTestResult] 
					UPDATE [dbo].CandidateTestResult SET 
									 TestResult=@TestResult
									,Rating	=@Rating
									,Comment=@Comment
									,CandidateID=@CandidateID
							 WHERE CandidateTestID=@CandidateTestID
					 
				END
			EXEC dbo.[usp_Get_CandidateTestResult]  @CandidateID 
		END	
	ELSE IF(@CandidateTestID<>0)
		BEGIN   --delete [CandidateTestResult]
			SELECT @CandidateID=Candidateid FROM [CandidateTestResult] WITH(NOLOCK) WHERE CandidateTestID=@CandidateTestID
			if (@CandidateID<>0)
				BEGIN
					DELETE [dbo].[CandidateTestResult]  WHERE CandidateTestID=@CandidateTestID
					 	
					EXEC dbo.[usp_Get_CandidateTestResult]  @CandidateID 
				END
		END
	
	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO


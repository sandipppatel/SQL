
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 28/11/2017
	-- Description	: Insert/update CandidateTestResult for Candidate
	-- Parameters	:	
-- =============================================
CREATE PROCEDURE [Beta_usp_IU_Candidate_TestResult]
	-- Add the parameters for the stored procedure here		
@CandidateTestID INT=0
,@TestResult VARCHAR(MAX)=NULL
,@Rating VARCHAR(50)=NULL
,@Comment VARCHAR(MAX)=NULL
,@CandidateID INT=0
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
 	IF(@CandidateID <> 0 AND @TestResult IS NOT NULL)
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM CandidateTestResult WITH (NOLOCK) WHERE CandidateTestID=@CandidateTestID)
				BEGIN		
					INSERT INTO [dbo].CandidateTestResult
						( 
						TestResult
						,Rating
						,Comment
						,CandidateID
						,CompanyID
						)  
					VALUES 
						(            
						@TestResult
						,@Rating
						,@Comment
						,@CandidateID
						,@CompanyID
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
									,CompanyID=@CompanyID
							 WHERE CandidateTestID=@CandidateTestID
					 
				END			
		END	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO


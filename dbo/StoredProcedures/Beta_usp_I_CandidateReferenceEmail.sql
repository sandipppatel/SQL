


CREATE PROCEDURE [Beta_usp_I_CandidateReferenceEmail]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 04/12/2017
	-- Description	: Insert CandidateReferenceEmail. Purpose is to get how many times sourcepros user has sent reference email to candidate.
	--				  Will return Total times Email sent to candidate, Last sent sate and Last sent by.
	-- Parameters	:	
	/*
	EXEC	 [dbo].[usp_I_CandidateReferenceEmail]
		 @CandidateRefEmailID INT = 0
	    ,@CandidateID INT = 11
	    ,@RefMailSentByUser INT = 22
	    ,@IsMailSent	BIT = 1
	*/
-- =============================================
-- Add the parameters for the stored procedure here		
@CandidateRefEmailID INT = 0
,@CandidateID INT = 0
,@RefMailSentByUser INT = 0
,@IsMailSent	BIT = 0
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY

	-- SET NOCOUNT ON added to prevent extra result sets from	
		SET NOCOUNT ON;
		
		IF(@CandidateID <> 0 AND @RefMailSentByUser <> 0)
			BEGIN			
				IF (@CandidateRefEmailID=0 
					OR NOT EXISTS (SELECT 1 FROM CandidateReferenceEmail WITH (NOLOCK) WHERE CandidateRefEmailID= @CandidateRefEmailID))
						BEGIN		
							INSERT INTO [dbo].[CandidateReferenceEmail]
								(
								  CandidateID 
								 ,RefMailSentDate
								 ,RefMailSentByUser
								 ,IsMailSent
								 ,CompanyID
								)  
							VALUES 
								( 
								   @CandidateID
								  ,GETDATE()
								  ,@RefMailSentByUser
								  ,@IsMailSent
								  ,@CompanyID						  
								) 							
						END	

				-- It will get the latest record with Total how many times email has been sent to candidate
				--EXEC dbo.[usp_Get_CandidateReferenceEmail]  @CandidateID
			END		
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO




CREATE PROCEDURE [usp_IU_CandidatePastEmployment]
-- =============================================
-- Author		: Nikita
-- Create date	: 07-1-2016
-- Description	: Insert/update/delete/Get CandidatePastEmployment -fro iud- will return list of CandidateReferenece for Candidate
-- Parameters	:	
/*
EXEC	 [dbo].[usp_IU_CandidatePastEmployment]
		@CandidatePastEmploymentID = 1,
		@EmployerName = N'Vertis Communications',
		@StartDate = N'2005-03-01 00:00:00.000',
		@EndDate = N'2009-02-01 00:00:00.000',
		@Comments = N'Veritis had major issues going out of business etc. She doubt that her records could be found. She can provide w2 upon request from RangamHR.',
		@Location = N'Chalfont, PA',
		@CandidateID = 278732
*/
-- =============================================
-- Add the parameters for the stored procedure here		
	     @CandidatePastEmploymentID INT=0
		,@EmployerName VARCHAR(500)=null
		,@StartDate DATETIME=null
		,@EndDate DATETIME=null
		,@Comments VARCHAR(1000)=null
		,@Location VARCHAR(500)=null
		,@CandidateID INT=0
		,@JobTitle VARCHAR(500)=null
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT=0
	
	IF(@CandidateID is not null and @CandidateID <> 0 and @EmployerName is not null and @StartDate is not null)
		BEGIN
			--add [CandidatePastEmployment] for new reference
			IF(@CandidatePastEmploymentID=0 
				OR not Exists (SELECT 1 FROM CandidatePastEmployment WITH (NOLOCK) WHERE CandidatePastEmploymentID= @CandidatePastEmploymentID))
				BEGIN		
					INSERT INTO [dbo].[CandidatePastEmployment]
						( 
						 EmployerName
						 ,StartDate
						 ,EndDate
						 ,Comments
						 ,Location
						 ,JobTitle
						 ,CandidateID
						)  
					VALUES 
						(            
						 RTRIM(LTRIM(@EmployerName))
						  ,@StartDate
						  ,@EndDate
						  ,@Comments
						  ,RTRIM(LTRIM(@Location))
						  ,@JobTitle
						  ,@CandidateID
						) 
					SET  @ID=IDENT_CURRENT('CANDIDATEPASTEMPLOYMENT')					
			END
			ELSE
				BEGIN
				 --update [CandidatePastEmployment] 
					UPDATE [dbo].[CandidatePastEmployment] SET 
									 EmployerName=RTRIM(LTRIM(@EmployerName))
									 ,StartDate=@StartDate
									 ,EndDate=@EndDate
									 ,Comments=@Comments
									 ,Location=RTRIM(LTRIM(@Location))
									 ,JobTitle = @JobTitle
									 ,CandidateID=@CandidateID
								WHERE CandidatePastEmploymentID= @CandidatePastEmploymentID
					SET  @ID=@CandidatePastEmploymentID
				END
			EXEC dbo.[usp_Get_CandidatePastEmployment]  @CandidateID 
		END
	--delete [CandidatePastEmployment]
	ELSE IF(@CandidatePastEmploymentID<>0)
	BEGIN
		SELECT @CandidateID=Candidateid FROM [CandidatePastEmployment] WITH(NOLOCK)  WHERE CandidatePastEmploymentID= @CandidatePastEmploymentID				
	   IF  (@CandidateID<>0)
			BEGIN				
				--DELETE [dbo].[CandidatePastEmployment]  WHERE CandidatePastEmploymentID= @CandidatePastEmploymentID
				UPDATE [dbo].[CandidatePastEmployment] SET IsActive = 1 Where CandidatePastEmploymentID= @CandidatePastEmploymentID
				SET  @ID=@CandidatePastEmploymentID
				
				EXEC dbo.[usp_Get_CandidatePastEmployment]  @CandidateID 
			END	
	END
	
	

	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO


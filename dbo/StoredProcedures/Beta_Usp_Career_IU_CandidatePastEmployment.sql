CREATE PROCEDURE [Beta_Usp_Career_IU_CandidatePastEmployment]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 25-March-2019
-- Description	: Insert/update/delete/Get CandidatePastEmployment -fro iud- will return list of CandidateReferenece for Candidate
-- Parameters	:	
/*
EXEC	 [dbo].[Beta_Usp_Career_IU_CandidatePastEmployment]
		@CandidatePastEmploymentID = 1,
		@EmployerName = N'Vertis Communications',
		@StartDate = N'2005-03-01 00:00:00.000',
		@EndDate = N'2009-02-01 00:00:00.000',
		@Comments = N'Veritis had major issues going out of business etc. She doubt that her records could be found. She can provide w2 upon request from RangamHR.',
		@Location = N'Chalfont, PA',
		@CandidateID = 278732


Update : Sweta Rana
Date : 19-11-2020
Desc : Added Candidate Past Employment Description Insert/Update (change was done for Rchilli)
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
		,@CandidatePastEmploymentDescription Varchar(MAX)=''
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
					IF NOT EXISTS(SELECT 1 FROM CandidatePastEmployment WITH (NOLOCK) WHERE EmployerName=RTRIM(LTRIM(@EmployerName)) AND CandidateID=@CandidateID AND IsActive <> 1)--CAB-7431;Added IsActive By Apeksha;11th-Oct-2021;
						BEGIN
							INSERT INTO [dbo].[CandidatePastEmployment]
								( 
								 EmployerName
								 ,StartDate
								 ,EndDate
								 ,Comments
								 ,Location
								 ,JobTitle
								 ,IsActive
								 ,CandidateID
								 ,PastEmploymentDescription
								)  
							VALUES 
								(            
								 RTRIM(LTRIM(@EmployerName))
								  ,@StartDate
								  ,@EndDate
								  ,@Comments
								  ,RTRIM(LTRIM(@Location))
								  ,@JobTitle
								  ,1
								  ,@CandidateID
								  ,@CandidatePastEmploymentDescription
								) 
							SET  @ID=IDENT_CURRENT('CANDIDATEPASTEMPLOYMENT')
						END					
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
									 ,PastEmploymentDescription=@CandidatePastEmploymentDescription
								WHERE CandidatePastEmploymentID= @CandidatePastEmploymentID
					SET  @ID=@CandidatePastEmploymentID
				END
			EXEC dbo.[Beta_Usp_Career_Get_CandidatePastEmployment]  @CandidateID 
		END
	--delete [CandidatePastEmployment]
	ELSE IF(@CandidatePastEmploymentID<>0)
	BEGIN
		SELECT @CandidateID=Candidateid FROM [CandidatePastEmployment] WITH(NOLOCK)  WHERE CandidatePastEmploymentID= @CandidatePastEmploymentID				
	   IF  (@CandidateID<>0)
			BEGIN				
				--DELETE [dbo].[CandidatePastEmployment]  WHERE CandidatePastEmploymentID= @CandidatePastEmploymentID
				UPDATE [dbo].[CandidatePastEmployment] SET IsActive = 0 Where CandidatePastEmploymentID= @CandidatePastEmploymentID
				SET  @ID=@CandidatePastEmploymentID
				
				EXEC dbo.[Beta_Usp_Career_Get_CandidatePastEmployment]  @CandidateID 
			END	
	END
	
	

	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO


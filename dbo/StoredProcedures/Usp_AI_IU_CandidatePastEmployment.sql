

CREATE PROCEDURE [Usp_AI_IU_CandidatePastEmployment]
-- =============================================
-- Author		: Sunil jadhav
-- Create date	: 24-1-2023
-- Description	: Insert/update/delete/Get CandidatePastEmployment -fro iud- will return list of CandidateReferenece for Candidate
-- Parameters	:	
/*
EXEC	 [dbo].[Usp_AI_IU_CandidatePastEmployment]
		@CandidatePastEmploymentID = 1,
		@EmployerName = N'Vertis Communications',
		@StartDate = N'2005-03-01 00:00:00.000',
		@EndDate = N'2009-02-01 00:00:00.000',
		@Comments = N'Veritis had major issues going out of business etc. She doubt that her records could be found. She can provide w2 upon request from RangamHR.',
		@Location = N'Chalfont, PA',
		@CandidateID = 278732,
		@YearsOfExperience,
		@SkillsID,
		@ExperienceType
*/
-- =============================================
/*
--Change History
--Sr,No         Name                   Date              CAB ID/Reason                       Changes 
	1		Anugrah Shrivastava	     18/07/23		Empty JobTitle was getting inserted		Checked if @JobTitle parametere is NULL in the IF condition
    2)     Sunil Jadhav           26 Nov 2023      Updated logic To tunne the performance           to avoid unnessesory reads in where condition
    3       Anugrah Shrivastava   22 August 2023   Added ISNULL condition in UPDATE query	Will update only those parameters which are passed
    4       Anugrah Shrivastava		28 Dec 2023   Default IsCurrentlyWorkingHere value for each experience was set 1			Added IsCurrentlyWorkingHere parameter to pass from python

*/
-- Add the parameters for the stored procedure here		
	     @CandidatePastEmploymentID INT=0
		,@EmployerName VARCHAR(500)=null
		,@StartDate DATETIME=null
		,@EndDate DATETIME=null
		,@Comments VARCHAR(1000)=null
		,@Location VARCHAR(500)=null
		,@CandidateID INT=0
		,@IsActive BIT = 0
		,@JobTitle VARCHAR(500)=null
		,@PastEmploymentDescription Varchar(MAX)=''
		,@YearsOfExperience decimal(5,2)=NULL
	    ,@SkillsID VARCHAR (MAX)=NULL
	    ,@ExperienceType varchar (50)=NULL
		,@IsCurrentlyWorkingHere BIT = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	--DECLARE @ID INT=0

	SELECT @EmployerName =  LOWER(RTRIM(LTRIM( @EmployerName )))
	     , @JobTitle     =  LOWER(RTRIM(LTRIM( @JobTitle     )))
	
	IF(@CandidateID IS NOT NULL AND @CandidateID <> 0 AND @EmployerName IS NOT NULL AND @StartDate IS NOT NULL AND @JobTitle IS NOT NULL)
		BEGIN
			
		IF NOT EXISTS(SELECT 1 FROM CandidatePastEmployment WITH(NOLOCK) WHERE CandidateID = @CandidateID AND EmployerName = @EmployerName AND StartDate = @StartDate AND JobTitle = @JobTitle)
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
						 ,IsActive
						 ,PastEmploymentDescription
						 ,YearsOfExperience 
						 ,SkillsID          
						 ,ExperienceType 
						 ,IsCurrentlyWorkingHere   						 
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
						  ,@IsActive
						  ,@PastEmploymentDescription
						  ,@YearsOfExperience 
						  ,@SkillsID          
						  ,@ExperienceType   
						  ,@IsCurrentlyWorkingHere 						  
						)
			END	
		ELSE
			BEGIN
				UPDATE [dbo].[CandidatePastEmployment] 
				SET  EndDate = ISNULL(@EndDate, EndDate),
				     Location = ISNULL(@Location, Location),
				     PastEmploymentDescription = ISNULL(@PastEmploymentDescription,PastEmploymentDescription),
				     YearsOfExperience = ISNULL(@YearsOfExperience, YearsOfExperience),
				     SkillsID = ISNULL(@SkillsID,SkillsID),
				     ExperienceType = ISNULL(@ExperienceType, ExperienceType),
					 IsCurrentlyWorkingHere = ISNULL(@IsCurrentlyWorkingHere, IsCurrentlyWorkingHere)
				WHERE   CandidateID = @CandidateID 
				    AND EmployerName  =  @EmployerName
				    AND StartDate     =    @StartDate 
				    AND JobTitle      =     @JobTitle
			END			
	
		END

     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO


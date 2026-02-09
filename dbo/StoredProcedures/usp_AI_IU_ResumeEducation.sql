CREATE PROCEDURE [usp_AI_IU_ResumeEducation]

-- =============================================
-- Author		: Sunil jadhav
-- Create date	: 01-02-2023
-- Description	: Insert/update ResumeEducation
/* 	
	Parameters	: [dbo].[usp_IU_ResumeEducation]
							 124434
							 N'Bachelor''s Degree'
							,null
							,N'STOCKTON UNIVERSITY , '
							,null
							--,1
							,794566
							,0
							,null
							,null
							,''
							,null
							,'08094'
							,773318
*/
/*
--Change History
--Sr,No         Name                   Date              CAB ID/Reason                       Changes 
    1       Anugrah Shrivastava   22 August 2023   Added ISNULL condition in UPDATE query	Will update only those parameters which are passed
	2)     Sunil Jadhav           26 Nov 2023      Updated logic To tunne the performance           to avoid unnessesory reads in where condition
*/
-- =============================================
	-- Add the parameters for the stored procedure here		
	   @CandidateID INT = 0,
	   @DegreeName VARCHAR(255)=NULL
	  ,@InstitutionName VARCHAR(255)=NULL
	  ,@EducationDetails VARCHAR(max)=NULL
	  ,@PassingYear int=NULL
	 -- ,@CandidateEducationID int=0
	  ,@ResumeID int=0
	  ,@IsGraduate bit=0
	  ,@Major VARCHAR(50)=NULL
	  ,@Minor VARCHAR(50)=NULL
	  ,@Address1 VARCHAR(200)=NULL
	  ,@Address2  VARCHAR(200)=NULL
	  ,@ZIPCode NVARCHAR(15)=NULL
	  ,@ZIPCodeID INT = 0
	  ,@AddressID int =null	 
	  ,@DegreeAbrreviation Varchar (255) =  NULL
	  ,@DegreeType         Varchar (255) = NULL
	  ,@Grade              NVarchar (100) = NULL
	  ,@StartDate          DateTime  = NULL
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	

	IF (@ResumeID = 0)
	BEGIN
		SELECT @ResumeID = ResumeID
		FROM CandidateResume  WITH(NOLOCK)
		WHERE CandidateID = @CandidateID
	END


	IF(@ZIPCodeID = 0)
	BEGIN
		SELECT @ZIPCodeID = ZIPCodeID FROM  ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode=@ZIPCode
	END
	 
	IF(@ZIPCodeID = 0)
	BEGIN
	   SET @ZIPCodeID=null
	END

	IF(@ResumeID<>0)
	BEGIN
	IF(((@DegreeName IS NOT NULL AND @DegreeName!='')OR (@InstitutionName IS NOT NULL AND @InstitutionName!=''))
		AND NOT EXISTS(SELECT 1 FROM [ResumeEducation] WITH(NOLOCK) WHERE ResumeID = @ResumeID AND DegreeName = @DegreeName))
			--insert						
			BEGIN
						INSERT INTO [dbo].[ResumeEducation]
							( 
							   DegreeName
							  ,InstitutionName
							  ,EducationDetails
							  ,PassingYear
							  ,IsGraduate
							  ,Major
							  ,Minor
							  ,ResumeID
							  ,Address1
							  ,ZIPCodeID
							  ,DegreeAbrreviation 
							  ,DegreeType         
							  ,Grade              
							  ,StartDate          
							)  
						VALUES 
							(            
							   @DegreeName
							  ,@InstitutionName
							  ,@EducationDetails
							  ,@PassingYear
							  ,@IsGraduate
							  ,@Major
							  ,@Minor
							  ,@ResumeID
							  ,@Address1
							  ,@ZIPCodeID
							  ,@DegreeAbrreviation
							  ,@DegreeType        
							  ,@Grade             
							  ,@StartDate         
							  ) 

					END
			--update
	ELSE
		BEGIN		 
			UPDATE  [dbo].[ResumeEducation] 
						SET 
							 DegreeName			= ISNULL(@DegreeName, DegreeName)
							,InstitutionName	= ISNULL(@InstitutionName, InstitutionName)
							,EducationDetails	= ISNULL(@EducationDetails, EducationDetails)
							,PassingYear		= ISNULL(@PassingYear, PassingYear)
							,IsGraduate			= ISNULL(@IsGraduate, IsGraduate)
							,Major				= ISNULL(@Major, Major)
							,Minor				= ISNULL(@Minor, Minor)
							,Address1			= ISNULL(@Address1, Address1)
							,ZIPCodeID			= ISNULL(@ZIPCodeID, ZIPCodeID)
							,DegreeAbrreviation = ISNULL(@DegreeAbrreviation, DegreeAbrreviation)
							,DegreeType         = ISNULL(@DegreeType, DegreeType)      
							,Grade              = ISNULL(@Grade, Grade)             
							,StartDate          = ISNULL(@StartDate, StartDate)         
						WHERE ResumeID = @ResumeID AND DegreeName = @DegreeName		
		END
	END

	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO


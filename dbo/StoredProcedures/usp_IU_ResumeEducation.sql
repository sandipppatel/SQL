
-- =============================================
-- Author		: Nikita
-- Create date	: 06-10-2015
-- Description	: Insert/update ResumeEducation
/* 	
	Parameters	: [dbo].[usp_IU_ResumeEducation]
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
-- =============================================
CREATE PROCEDURE [usp_IU_ResumeEducation]
	-- Add the parameters for the stored procedure here		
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
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	


	 --add/update addressmaster
	 --EXEC dbo.usp_IU_AddressMaster 
		--						 @Address1
		--						,@Address2
		--						,@ZIPCode
		--						,@AddressID
		--						,@AddressID OUTPUT

	--DECLARE @ZIPCodeID INT=NULL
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
	IF(((@DegreeName IS NOT NULL AND @DegreeName!='')
				OR (@EducationDetails IS NOT NULL AND @EducationDetails!='')
				OR (@Major IS NOT NULL AND @Major!='') 
				OR (@Minor IS NOT NULL AND @Minor!='')
				 )
		AND NOT EXISTS(SELECT 1 FROM [ResumeEducation] WITH(NOLOCK) WHERE ResumeID = @ResumeID))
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
							) 

					END
			--update
	--ELSE
	--	BEGIN		 
	--		UPDATE  [dbo].[ResumeEducation] 
	--					SET 
	--						 DegreeName=@DegreeName
	--						,InstitutionName=@InstitutionName
	--						,EducationDetails=@EducationDetails
	--						,PassingYear=@PassingYear
	--						,IsGraduate=@IsGraduate
	--						,Major=@Major
	--						,Minor=@Minor
	--						--,ResumeID=@ResumeID
	--						,Address1=@Address1
	--						,ZIPCodeID=@ZIPCodeID
	--					WHERE ResumeID = @ResumeID			
	--	END
	END

	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO


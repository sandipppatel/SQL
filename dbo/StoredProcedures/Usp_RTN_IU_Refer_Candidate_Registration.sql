CREATE PROCEDURE [Usp_RTN_IU_Refer_Candidate_Registration]
-- ============================================================
-- Author      : Surbhi Yadav
-- Create date : 21-10-2017
-- Description : Insert/update Refer Candidate Info
-- ============================================================
	-- Add the parameters for the stored procedure here		
	@CandidateID INT = 0
	
	--Personal Information
	
	,@FirstName VARCHAR(50) = NULL
	,@LastName  VARCHAR(50) = NULL
	,@Email     VARCHAR(255) = NULL
	,@CurrentCompany  VARCHAR(MAX)=NULL
	
	--CandidatePhone
	,@Mobile VARCHAR(15) = NULL
	
	--Resume Detail
	,@ResumeID INT = 0
	--,@ResumeLabel VARCHAR(100) = NULL
	--,@HTMLResumeContent VARCHAR(MAX) = NULL
	--,@ResumeContent	VARCHAR(MAX) = NULL
	--,@ResumeCreatedDate DATETIME = NULL

	,@MediaName     VARCHAR(300)   = NULL --'MediaName -  test', 
    ,@FileExtension VARCHAR(10)    = NULL--'.pdf',
    ,@MediaType     VARCHAR(255)   = NULL--'Application/pdf', --@MediaType
    ,@MediaContent  VARBINARY(MAX) = NULL --CAST(' ' as VARBINARY(max))--@MediaContent
	
	AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		IF(@CandidateID = 0
                OR @CandidateID IS NULL) 
               --AND @IsReqBySocialSite = 0
                 BEGIN ----------  Insert record
			 
                     INSERT INTO [dbo].[CandidateMaster]
                     (
                      FirstName,
                      LastName,
                      Email,
                      Mobile,
					  AdditionalInfo,
                      CreatedDate
                     )
                     VALUES
                     (
                      RTRIM(LTRIM(@FirstName)),
                      RTRIM(LTRIM(@LastName)),
                      RTRIM(LTRIM(LOWER(@Email))),
                      @Mobile,
					  @CurrentCompany,
                      GETDATE()
                      

                     );
                     SET @CandidateID = IDENT_CURRENT('CandidateMaster');
                   
				   END
				    /*Get Resume URL*/
             DECLARE @SiteURL VARCHAR(500)= NULL, @Path varchar(500) , @IsActive BIT = 0;
             SELECT @SiteURL = URLName
             FROM WebsiteURL
             WHERE URLID = 2;
		   /*Get Resume  URL*/

             DECLARE @ID INT
             BEGIN TRANSACTION;
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM [dbo].SubmissionResume
                   WHERE ResumeID = @ResumeID
               ))
                 BEGIN
                     INSERT INTO [dbo].SubmissionResume
                     (CandidateID,
                      [FileName],
                      FileExtension,
                      FileType,
                      FileContent,
                      CreatedBy,
                      CreatedDate,
                      ModifiedBy,
                      ModifiedDate
                     )
                     VALUES
                     (@CandidateID,
                      REPLACE(@MediaName, ',', ''),
                      @FileExtension,
                      @MediaType,
                      @MediaContent,
                      NULL,
                      GETDATE(),
                      NULL,
                      GETDATE()
                     );
                     SELECT @ID = IDENT_CURRENT('SubmissionResume');
				 SELECT @Path = CONVERT( VARCHAR(200), @SiteURL) + RTRIM(LTRIM(STR(@ID))) ;
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].SubmissionResume
                       SET
                           ModifiedDate = GETDATE(),
					  IsActive = @IsActive
                     WHERE ResumeID = @ResumeID and CandidateID = @CandidateID;

                     SET @ID = @ResumeID;
				 IF @IsActive = 1
				    BEGIN
					   SELECT @Path = CONVERT( VARCHAR(200), @SiteURL) + RTRIM(LTRIM(STR(@CandidateID))) ;
				    END

                 END;
             COMMIT TRANSACTION;
             IF @@TRANCOUNT = 0
                 BEGIN
				 
				 IF @IsActive = 1
				    BEGIN
					   
					   SELECT *, @ID AS ResumeID, @Path AS FilePath, @CandidateID AS CandidateID, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
					   FROM DBO.UDF_GetSPStatusAndMessage(1, 17);
					   
				    END
				    ELSE  IF @IsActive = 0
				    BEGIN

					   SELECT *, @ID AS ResumeID, '' AS FilePath, @CandidateID AS CandidateID, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
					   FROM DBO.UDF_GetSPStatusAndMessage(1, 172);

				    END

                 END;


		SET NOCOUNT OFF;
		END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


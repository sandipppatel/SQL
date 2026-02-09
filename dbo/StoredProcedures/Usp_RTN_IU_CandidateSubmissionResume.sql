CREATE PROCEDURE [Usp_RTN_IU_CandidateSubmissionResume]
	
/*
Author		: Sandip Patel
Created On	: 05/01/2018
Description	: Insert every time Candiate resume in table. 
Parameters	:
			EXEC  [dbo].[Usp_RTN_IU_CandidateSubmissionResume]
				//Will provide you param soon		
Select * from CandidateMaster Where email = 'kapilkumar@Rangam.com'
SELECT Top 10 * FROM [dbo].SubmissionResume ORDER BY  ResumeID DESC   --- 97754
SELECT * FROM DBO.UDF_GetSPStatusAndMessage(1, 172);

 DECLARE 
*/
@ResumeID      INT            =  0,--97760,
@CandidateID   INT            =  0,--1241124,
@MediaName     VARCHAR(300)   = NULL, --'MediaName -  test', 
@FileExtension VARCHAR(10)    = NULL,--'.pdf',
@MediaType     VARCHAR(255)   = NULL, --'Application/pdf', --@MediaType
@MediaContent  VARBINARY(MAX) = NULL --CAST(' ' as VARBINARY(max))--@MediaContent
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;

		  
		   DECLARE  @IsActive BIT = 1 

		   IF @ResumeID > 0 and @CandidateID > 0 
			 BEGIN
				SET @IsActive = 0
			 END
		   /*Get Resume URL*/
             DECLARE @SiteURL VARCHAR(500)= NULL, @Path varchar(500);
             SELECT @SiteURL = URLName
             FROM WebsiteURL
             WHERE URLID = 2;
		   /*Get Resume  URL*/

             DECLARE @ID INT, @CreatedOrModifiedBy INT=
             (
                 SELECT UserID
                 FROM UserMaster  WITH(NOLOCK)
                 WHERE DisplayUserName = 'RTN'
             );
             BEGIN TRANSACTION;
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM [dbo].SubmissionResume
                   WHERE ResumeID = @ResumeID
               ))
                 BEGIN
				  IF @MediaContent is null 
				   BEGIN
					GOTO FMedia;
				   END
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
                      @CreatedOrModifiedBy,
                      GETDATE(),
                      @CreatedOrModifiedBy,
                      GETDATE()
                     );
                     SELECT @ID = IDENT_CURRENT('SubmissionResume');
				 SELECT @Path = CONVERT( VARCHAR(200), @SiteURL) + RTRIM(LTRIM(STR(@ID))) ;
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].SubmissionResume
                       SET
                           ModifiedBy = @CreatedOrModifiedBy,
                           ModifiedDate = GETDATE(),
					  IsActive = @IsActive
                     WHERE ResumeID = @ResumeID and CandidateID = @CandidateID;

                     SET @ID = @ResumeID;
				 IF @IsActive = 1
				    BEGIN
					   SELECT @Path = CONVERT( VARCHAR(200), @SiteURL) + RTRIM(LTRIM(STR(@CandidateID))) ;
				    END

                 END;
			
			 FMedia:
             COMMIT TRANSACTION;
             IF @@TRANCOUNT = 0
                 BEGIN
				 
				 IF @IsActive = 1
				    BEGIN
					   
					   SELECT *, @ID AS ResumeID, @Path AS FilePath, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
					   FROM DBO.UDF_GetSPStatusAndMessage(1, 17);
					   
				    END
				    ELSE  IF @IsActive = 0
				    BEGIN

					   SELECT *, @ID AS ResumeID, '' AS FilePath, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
					   FROM DBO.UDF_GetSPStatusAndMessage(1, 172);

				    END

                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
             EXEC uspErrorHandling;
             SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
             FROM DBO.UDF_GetSPStatusAndMessage(0, 165);
         END CATCH;
     END;

GO


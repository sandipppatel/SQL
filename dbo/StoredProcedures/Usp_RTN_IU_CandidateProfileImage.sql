
CREATE PROCEDURE [Usp_RTN_IU_CandidateProfileImage]
	
/*
Author		: Sandip Patel
Created On	: 24/11/2017
Description	: [Usp_IU_CandidateProfileImage]
Parameters	:
			EXEC  [dbo].[Usp_IU_CandidateProfileImage]
				//Will provide you param soon		
*/

@CandidateProfileImageID INT            = 0,
@CandidateID             INT            = 0,
@MediaName               VARCHAR(300)   = NULL, --@MediaName
@FileExtension           VARCHAR(10)    = NULL,
@MediaType               VARCHAR(255)   = NULL, --@MediaType
@MediaContent            VARBINARY(MAX) = NULL --@MediaContent
	
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             DECLARE @ID INT;
             DECLARE @SiteURL VARCHAR(500)= NULL, @Path varchar(500);
             SELECT @SiteURL = URLName
             FROM WebsiteURL
             WHERE URLID = 1;

            -- IF @CandidateID > 0 AND @CandidateProfileImageID = 0
            -- BEGIN
            --     SELECT @CandidateProfileImageID = CandidateProfileImageID 
            --     FROM CandidateProfileImage CPI
            --     WHERE CPI.CandidateID = @CandidateID;
            -- END;

             IF @CandidateID > 0
                AND (NOT EXISTS
                    (
                        SELECT 1
                        FROM [dbo].CandidateProfileImage WITH(NOLOCK)
                        WHERE CandidateProfileImageID = @CandidateProfileImageID
                    ))
                 BEGIN
                     INSERT INTO [dbo].CandidateProfileImage
                     (CandidateID,
                      [FileName],
                      FileExtension,
                      FileType,
                      FileContent,
                      CreatedDate
                     )
                     VALUES
                     (@CandidateID,
                      REPLACE(@MediaName, ',', ''),
                      @FileExtension,
                      @MediaType,
                      @MediaContent,
                      GETDATE()
                     );
                     SET @ID = IDENT_CURRENT('CandidateProfileImage');
                     SELECT @Path = CONVERT( VARCHAR(200), @SiteURL) + RTRIM(LTRIM(STR(@CandidateID))) ;
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].CandidateProfileImage
                       SET
                           CandidateID = @CandidateID,
                           [FileName] = REPLACE(@MediaName, ',', ''),
                           FileExtension = @FileExtension,
                           FileType = @MediaType,
                           FileContent = @MediaContent,
                           CreatedDate = GETDATE()
                     WHERE CandidateProfileImageID = @CandidateProfileImageID;
                     SET @ID = @CandidateProfileImageID;
                     SELECT @Path = CONVERT( VARCHAR(200), @SiteURL) + RTRIM(LTRIM(STR(@CandidateID))) ;
                 END;
             COMMIT TRANSACTION;
             IF @@TRANCOUNT = 0
                 BEGIN
                     SELECT *, @CandidateID as CandidateID, @ID AS CandidateProfileImageID  , @Path as FilePath, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
                     FROM DBO.UDF_GetSPStatusAndMessage(1, 17);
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


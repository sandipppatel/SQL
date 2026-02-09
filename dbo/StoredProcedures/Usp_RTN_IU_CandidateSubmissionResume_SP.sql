CREATE PROCEDURE [Usp_RTN_IU_CandidateSubmissionResume_SP]
	
/*====================================================
Author		: Sandip Patel
Created On	: 05/01/2018
Description	: Insert every time Candiate resume in table. 
Parameters	:
			EXEC  [dbo].[Usp_RTN_IU_CandidateSubmissionResume]
				//Will provide you param soon		
--======================================================
--Change history 
--Sr.No.      Name            Date                  Change                  Requested by 
--1)       Sunil Jadhav    2022-08-18         Return @CandidateID        App team request 
--=======================================================*/

@ResumeID      INT            = 0,
@CandidateID   INT            = 0,
@MediaName     VARCHAR(300)   = NULL, --@MediaName
@FileExtension VARCHAR(10)    = NULL,
@MediaType     VARCHAR(255)   = NULL, --@MediaType
@MediaContent  VARBINARY(MAX) = NULL --@MediaContent
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @IsActive BIT= 1;
             IF @ResumeID > 0
                AND @CandidateID > 0
                 BEGIN
                     SET @IsActive = 0;
                 END;

            DECLARE @Email VARCHAR(255)
		    SELECT Top 1 @Email=Email FROM TalentArbor.dbo.CandidateMaster WITH(NOLOCK) WHERE CandidateID=@CandidateID

			SELECT @CandidateID=Candidateid FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email

             /*Get Resume URL*/

             DECLARE @SiteURL VARCHAR(500)= NULL, @Path VARCHAR(500);
             SELECT @SiteURL = URLName
             FROM WebsiteURL
             WHERE URLID = 1;
		   
             /*Get Resume  URL*/

             DECLARE @ID INT, @CreatedOrModifiedBy INT=
             (
                 SELECT UserID
                 FROM UserMaster WITH (NOLOCK)
                 WHERE DisplayUserName = 'RTN'
             );
            -- BEGIN TRANSACTION;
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
                      @CreatedOrModifiedBy,
                      GETDATE(),
                      @CreatedOrModifiedBy,
                      GETDATE()
                     );
                   --  SELECT @ID = IDENT_CURRENT('SubmissionResume');
                     --SELECT @Path = REPLACE(REPLACE(@SiteURL, '#typeid#', 3), '#reqid#', RTRIM(LTRIM(STR(@ID))));
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].SubmissionResume
                       SET
                           ModifiedBy = @CreatedOrModifiedBy,
                           ModifiedDate = GETDATE()
                          -- IsActive = @IsActive
                     WHERE ResumeID = @ResumeID
                           AND CandidateID = @CandidateID;
                     --SET @ID = @ResumeID;
                     --IF @IsActive = 1
                     --    BEGIN
                     --        SELECT @Path = CONVERT( VARCHAR(200), @SiteURL) + RTRIM(LTRIM(STR(@CandidateID)));
                     --    END;
                 END;
           --  COMMIT TRANSACTION;
                          SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             --IF @@TRANCOUNT > 0
             --    BEGIN
             --        ROLLBACK TRANSACTION;
             --    END;
             EXEC uspErrorHandling;
             --SELECT *
             --FROM DBO.UDF_GetSPStatusAndMessage(0, 165);
         END CATCH;
     END;

GO


CREATE PROCEDURE [Usp_RTN_Get_CandidateResumes] 

/*
Author		 :	SANDIP PATEL
Created ON.	 :	12/03/2018
Description	 :	Candidate Master info for individual candidate profile details for RTN app.
Parameter		 :	EXEC [Usp_RTN_Get_CandidateResumes] @CandidateID = 1241185
				EXEC [Usp_RTN_Get_CandidateResumes] @Email=N'kapilkumar@rangam.com'
				EXEC [Usp_RTN_Get_CandidateResumes] @CandidateID=1, @Email=N'chowsonya@yahoo.com'
*/

@CandidateID INT          = 0,
@Email       VARCHAR(255) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF @CandidateID IS NULL
                 BEGIN
                     SET @CandidateID = 0;
                 END;

             /*Get Resume Profile URL*/

             DECLARE @ProfileSiteURL VARCHAR(200)= NULL;
             SELECT @ProfileSiteURL = URLName
             FROM WebsiteURL WITH (NOLOCK)
             WHERE URLID = 2;
             IF EXISTS
             (
                 SELECT 1
                 FROM vw_CandidateBasicDetail cand WITH (nolock)
                      INNER JOIN SubmissionResume SR WITH (nolock) ON SR.CandidateID = cand.CandidateID
                 WHERE (cand.CandidateID = @CandidateID
                       OR cand.Email = @Email ) AND SR.IsActive = 1
             )
                 BEGIN
                     SELECT cand.CandidateID,
                                  ISNULL(SR.ResumeID, 0) AS ResumeID,
                                  SR.[FileName] AS ResumeFileName,
                                  SR.FileExtension AS ResumeFileExtension,
                                  SR.FileType AS ResumeFileType,
                                  CONVERT( VARCHAR(200), @ProfileSiteURL) + RTRIM(LTRIM(STR(sr.ResumeID))) [ResumeFileURL],
                                  SR.CreatedDate
                     FROM vw_CandidateBasicDetail cand WITH (nolock)
                          INNER JOIN SubmissionResume SR WITH (nolock) ON SR.CandidateID = cand.CandidateID
                     WHERE(((@CandidateID <> 0
                             AND cand.CandidateID = @CandidateID)
                            OR (@CandidateID = 0
                                AND 1 = 1))
                           AND (((@Email <> ''
                                  AND @Email IS NOT NULL)
                                 AND cand.Email = @Email)
                                OR ((@Email = ''
                                     OR @Email IS NULL)
                                    AND 1 = 1)))				   
							  AND SR.IsActive = 1
                     ORDER BY SR.CreatedDate DESC;
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT *
             FROM DBO.UDF_GetSPStatusAndMessage(0, 15);
         END CATCH;
     END;

GO




CREATE PROCEDURE [USP_AI_Get_CandidateResumesByJobTitle] 
/*
Author		 : Sunil Jadhav.
Updated On	 : 11/08/2023
Description	 : Fecth records for Candidate Resume
Parameters	 : EXEC [USP_AI_Get_CandidateResumesByJobTitle]   
                                      @StartLatitude  =  28.005500, 
									  @StartLongitude = -82.549400,	
                                      @CountryID      = 1	,		    
                                      @Miles          = 30,
                                      @Jobtitle        = 'DATA Scintist'

*/
--DECLARE 
@StartLatitude FLOAT=0,
@StartLongitude FLOAT=0,	
@CountryID  int  = 1	,		    
@Miles         INT = 30,
@Jobtitle VARCHAR(1000)= NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             DECLARE @GEO1 GEOGRAPHY, @Str VARCHAR(4000)= '',  @JobTitleID INT= 0, @IsRemoteLocation BIT= 0;

			 BEGIN
			          BEGIN TRY
                 SELECT @STR = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(LEFT(@Jobtitle,
                                                                                                                                                                    CASE
                                                                                                                                                                        WHEN CHARINDEX('(', @Jobtitle) > 1
                                                                                                                                                                        THEN CHARINDEX('(', @Jobtitle)-1
                                                                                                                                                                        ELSE LEN(@Jobtitle)
                                                                                                                                                                    END), 'jr.', ''), 'Sr.', ''), 'junior', ''), 'senior', ''), '-', ','), '/', ','), '_', ','), '$', ','), ' IV', ''), 'IV ', ''), 'III', ''), 'II', ''), ' V', ''), 'V ', ''), ' I', ''), 'I ', '');
                 SET @Str = LTRIM(RTRIM(@Str));
                 SELECT @STR = STUFF(
                                    (
                                        SELECT ' OR '+data
                                        FROM dbo.split(@Str, ' ')
                                        WHERE LEN(data) > 2
                                        FOR XML PATH('')
                                    ), 1, 3, '');
		
						
                --SELECT @STR  as test
                 IF EXISTS(SELECT 1
                 FROM [dbo].CandidateMaster CM1 WITH (NOLOCK)
                      LEFT JOIN [dbo].CandidateResume CR1 WITH (NOLOCK) ON CR1.CandidateID = CM1.CandidateID
                 WHERE CONTAINS(cr1.ResumeContent, @Str))
			  BEGIN
				GOTO ForSearch;
			  END
             END TRY
             BEGIN CATCH
                 --sELECT 2
                 SELECT @Str = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(LEFT(jtm.JobTitleText,
                                                                                                                                                                        CASE
                                                                                                                                                                            WHEN CHARINDEX('(', jtm.JobTitleText) > 1
                                                                                                                                                                            THEN CHARINDEX('(', jtm.JobTitleText)-1
                                                                                                                                                                            ELSE LEN(jtm.JobTitleText)
                                                                                                                                                                        END), 'jr.', ''), 'Sr.', ''), 'junior', ''), 'senior', ''), '-', ','), '/', ','), '_', ','), '$', ','), ' IV', ''), 'IV ', ''), 'III', ''), 'II', ''), ' V', ''), 'V ', ''), ' I', ''), 'I ', '')
                 FROM JobTitleMaster jtm WITH (NOLOCK)
                 WHERE JobTitleID IN
                 (
                     SELECT JobTitleID
                     FROM RequirementMaster WITH (NOLOCK)
                     WHERE RequirementID = 65573
                 );
                 SELECT @Str = REPLACE(LTRIM(RTRIM(@str)), ' ', ' OR ');
                 SELECT @Str = REPLACE(REPLACE(REPLACE(REPLACE(@STR, ',', ' OR '), ' OR_OR ', ' OR '), 'OR  OR', ' OR '), 'OR   OR', ' OR ');
             END CATCH;


		   END



		   ForSearch:
             IF @StartLatitude IS NULL
                AND @StartLongitude IS NULL
                AND @IsRemoteLocation = 0
                 BEGIN
                     GOTO EmptyData;
                 END;
             ELSE
             IF @StartLatitude IS NOT NULL
                AND @StartLongitude IS NOT NULL
                AND @IsRemoteLocation = 0
                 BEGIN
                     SET @geo1 = GEOGRAPHY ::Point(@StartLatitude, @StartLongitude, 4326);
                 END;
             IF @IsRemoteLocation = 0
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM [dbo].CandidateMaster CM WITH (NOLOCK)
                              INNER JOIN [dbo].[CandidateContactTxn] CCR WITH (NOLOCK) ON CM.CandidateID = CCR.CandidateID
                              INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCR.AddressID
                              INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
                              LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                         WHERE cm.CompanyID = 1
								AND CM.CountryID = @CountryID

                               --AND (CAST(cm.ModifiedDate AS DATE) > DATEADD(month, -72, GETDATE())
                               --     OR CAST(cm.CreatedDate AS DATE) > DATEADD(month, -72, GETDATE()))
                               AND ROUND((@geo1.STDistance(GEOGRAPHY ::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) <= @MILES
                         AND Latitude IS NOT NULL
                         AND Longitude IS NOT NULL
                         AND NOT EXISTS
                         (
                             SELECT 1
                             FROM CandidateFlag CF WITH (NOLOCK)
                             WHERE CF.FlagID IN(8, 11, 14)
                             AND CF.CandidateID = CM.CandidateID
                         )
                     AND CONTAINS(cr.ResumeContent, @Str)
                     AND NOT EXISTS
                         (
                             SELECT 1
                             FROM Beta_vw_HiredCandidateList hc WITH (NOLOCK)
                             WHERE hc.CandidateID = CM.CandidateID
                         )
                     )
                         BEGIN
                             SELECT CandidateID,
                                    ResumeText,
                                    LastUpdate--, Miles, profiledate  
                             FROM
                             (
                                 SELECT TOP 20000 cm.CandidateID,
                                                  CR.ResumeContent AS ResumeText,
                                                  LastUpdate = (DATEDIFF(month, cm.ProfileUpdatedOn, GETDATE())),
                                                  ROUND((@geo1.STDistance(GEOGRAPHY ::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) Miles,
                                                  isnull(Cm.ModifiedDate, Cm.CreatedDate) AS profiledate
                             --Select Count(1)

                                 FROM [dbo].CandidateMaster CM WITH (NOLOCK)
                                      INNER JOIN [dbo].[CandidateContactTxn] CCR WITH (NOLOCK) ON CM.CandidateID = CCR.CandidateID
                                      INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCR.AddressID
                                      INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
                                      LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                                 WHERE cm.CompanyID = 1
								 AND CM.CountryID = @CountryID
                                       --AND (CAST(cm.ModifiedDate AS DATE) > DATEADD(month, -72, GETDATE())
                                       --     OR CAST(cm.CreatedDate AS DATE) > DATEADD(month, -72, GETDATE()))
                                       AND ROUND((@geo1.STDistance(GEOGRAPHY ::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) <= @MILES
                             AND Latitude IS NOT NULL
                             AND Longitude IS NOT NULL
                             AND NOT EXISTS
                                 (
                                     SELECT 1
                                     FROM CandidateFlag CF WITH (NOLOCK)
                                     WHERE CF.FlagID IN(8, 11, 14)
                                     AND CF.CandidateID = CM.CandidateID
                                 )
                             AND CONTAINS(cr.ResumeContent, @Str)
                             AND NOT EXISTS
                                 (
                                     SELECT 1
                                     FROM Beta_vw_HiredCandidateList hc WITH (NOLOCK)
                                     WHERE hc.CandidateID = CM.CandidateID
                                 )
                             ) x
                             ORDER BY Miles ASC,
                                      profiledate DESC;
                         END;
                     ELSE
                         BEGIN
                             EmptyData:
                             SELECT 640339 AS CandidateID,
                                    'Sample Resume' AS ResumeText,
                                    1 AS LastUpdate;
                         END;
                 END;
             ELSE
             IF @IsRemoteLocation = 1
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM [dbo].CandidateMaster CM WITH (NOLOCK)
                              INNER JOIN [dbo].[CandidateContactTxn] CCR WITH (NOLOCK) ON CM.CandidateID = CCR.CandidateID
                              LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                         WHERE cm.CompanyID = 1
							   AND CM.CountryID = @CountryID
                               AND (CAST(cm.ModifiedDate AS DATE) > DATEADD(month, -6, GETDATE())
                                    OR CAST(cm.CreatedDate AS DATE) > DATEADD(month, -6, GETDATE()))
                               AND NOT EXISTS
                         (
                             SELECT 1
                             FROM CandidateFlag CF WITH (NOLOCK)
                             WHERE CF.FlagID IN(8, 11, 14)
                             AND CF.CandidateID = CM.CandidateID
                         )
                              AND CONTAINS(cr.ResumeContent, @Str)
                              AND NOT EXISTS
                         (
                             SELECT 1
                             FROM Beta_vw_HiredCandidateList hc WITH (NOLOCK)
                             WHERE hc.CandidateID = CM.CandidateID
                         )
                     )
                         BEGIN
                             SELECT CandidateID,
                                    ResumeText,
                                    LastUpdate
                             FROM
                             (
                                 SELECT TOP 20000 cm.CandidateID,
                                                  CR.ResumeContent AS ResumeText,
                                                  LastUpdate = (DATEDIFF(month, cm.ProfileUpdatedOn, GETDATE())),
                                                  isnull(Cm.ModifiedDate, Cm.CreatedDate) AS profiledate
                                 FROM [dbo].CandidateMaster CM WITH (NOLOCK)
                                      LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                                 WHERE cm.CompanyID = 1
									   AND CM.CountryID = @CountryID
                                       AND (CAST(cm.ModifiedDate AS DATE) > DATEADD(month, -6, GETDATE())
                                            OR CAST(cm.CreatedDate AS DATE) > DATEADD(month, -6, GETDATE()))
                                       AND NOT EXISTS
                                 (
                                     SELECT 1
                                     FROM CandidateFlag CF WITH (NOLOCK)
                                     WHERE CF.FlagID IN(8, 11, 14)
                                     AND CF.CandidateID = CM.CandidateID
                                 )
                                      AND CONTAINS(cr.ResumeContent, @Str)
                                      AND NOT EXISTS
                                 (
                                     SELECT 1
                                     FROM Beta_vw_HiredCandidateList hc WITH (NOLOCK)
                                     WHERE hc.CandidateID = CM.CandidateID
                                 )
                             ) x
                             ORDER BY profiledate DESC;
                         END;
                     ELSE
                         BEGIN
                             SELECT 640339 AS CandidateID,
                                    'Sample Resume' AS ResumeText,
                                    1 AS LastUpdate;
                         END;
                 END;

		   --Select @Str;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT 640339 AS CandidateID,
                    'Sample Resume' AS ResumeText,
                    1 AS LastUpdate;
         END CATCH;
     END;

GO


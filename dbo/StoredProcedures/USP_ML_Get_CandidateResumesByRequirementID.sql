
CREATE PROCEDURE [USP_ML_Get_CandidateResumesByRequirementID] 
/*
Author		 : Sandip Patel.
Updated On	 : 16/09/2019
Description	 : Fecth records for Candidate Resume
Parameters	 : EXEC [USP_ML_Get_CandidateResumesByRequirementID]  65573 ,30 
 63866,61566,62251,62478,63539,63582,62738,62979
-----
Changed History
SrNo.		UpdatedDate			UpdatedBy				DESC
1			17-July-2023		Sandip Patel.			Candidate Filtered by countryid. That country is in Requirement.

DECLARE 
*/
 
@RequirementID INT = 0,
@Miles         INT = 30
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @StartLatitude FLOAT, @StartLongitude FLOAT;
             DECLARE @GEO1 GEOGRAPHY, @Str VARCHAR(4000)= '', @Jobtitle VARCHAR(1000)= '', @JobTitleID INT= 0, @IsRemoteLocation BIT= 0;
             --SET @Miles = 30;
			 DECLARE @CountryID  int  = 0
             IF EXISTS
             (
                 SELECT 1
                 FROM RequirementMaster
                 WHERE RequirementID = @RequirementID
                       AND IsRemoteLocation = 1
             )
                 BEGIN
                     SELECT @Jobtitle = JM.JobTitleText,
                            @IsRemoteLocation = 1,
							@CountryID = RM.CountryID
                     FROM RequirementMaster RM WITH (NOLOCK)
                          INNER JOIN JobTitleMaster JM WITH (NOLOCK) ON JM.JobTitleID = RM.JobTitleID
                     WHERE RM.RequirementID = @RequirementID;
                 END;
             ELSE
                 BEGIN
                     SELECT @StartLatitude = Latitude,
                            @StartLongitude = Longitude					    ,
                            --@Zipcode = zm.ZIPCode
                            @JobTitleID = RM.JobTitleID,
                            @Jobtitle = JM.JobTitleText,
							@CountryID = RM.CountryID
                     FROM Zipcodemaster zm WITH (NOLOCK)
                          INNER JOIN AddressMaster AM WITH (NOLOCK) ON Am.ZIPCodeID = zm.ZIPCodeID
                          INNER JOIN RequirementLocation RL WITH (NOLOCK) ON Rl.AddressID = Am.AddressID
                          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON Rl.RequirementID = Rm.RequirementID
                          INNER JOIN JobTitleMaster JM WITH (NOLOCK) ON JM.JobTitleID = RM.JobTitleID
                     WHERE RL.RequirementID = @RequirementID;
                 END;
			 -- Select @Jobtitle
 


 --IF EXISTS( Select 1 from RchilliSkillDetails RCL WITH(NOLOCK) INNER join RequirementMaster RM WITH(NOLOCK) ON RCL.JobTitleID = RM.JobTitleID Where SkillRequired is not null and RM.RequirementID = @RequirementID)
	--		 BEGIN
	--			Select @Str = '('+ dbo.udf_ProperStringforFullTextSearch(CONCAT(ISNULL(SkillRequired,'""'),',', ISNULL(SkillPrefered,''))) +')'   from RchilliSkillDetails RCL WITH(NOLOCK) INNER join RequirementMaster RM WITH(NOLOCK) ON RCL.JobTitleID = RM.JobTitleID Where SkillRequired is not null and RM.RequirementID = @RequirementID
	--		 END	
	--		 ELSE
			 BEGIN

 /*
		    IF NOT EXISTS(SELECT 1 FROM JobTitleKeyWord WITH(NOLOCK) WHERE JobTitleID = @JobTitleID)
			 BEGIN
				--Select 'Not JobTitleKeyWord' 
				;WITH ReqList as(
				SELECT  DISTINCT RM.RequirementID 
				    FROM RequirementMaster RM WITH(NOLOCK) 
				    INNER JOIN RequirementSearchString RSS WITH(NOLOCK)  on RM.RequirementID  = RSS.RequirementID
				    WHERE RM.JobTitleID = @JobTitleID
				    )
				SELECT @str = ISNULL(STUFF(
				(Select Distinct  ' ' + SearchString from RequirementSearchString WITH(NOLOCK) Where RequirementID in (Select TOP 3 RequirementID FROM ReqList )  ORDER BY 1 DESC for xml path('')),1,1,''),'')  

				--IF @str is not null AND @str != ''
				--    BEGIN
				--	   INSERT INTO JobTitleKeyWord([JobTitleID], [KeyWordText], [CompanyID])
				--		  VALUES(@JobTitleID, @str, 1)
				--    END
				    --Select @str as 'STR'
			 END
			ELSE
			 BEGIN
				--Select 'Get JobTitleKeyWord'
				Select @str = KeyWordText FROM JobTitleKeyWord WITH(NOLOCK) WHERE JobTitleID = @JobTitleID
			 END
*/


             BEGIN TRY
                 --SELECT 1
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
                     WHERE RequirementID = @RequirementID
                 );
                 SELECT @Str = REPLACE(LTRIM(RTRIM(@str)), ' ', ' OR ');
                 SELECT @Str = REPLACE(REPLACE(REPLACE(REPLACE(@STR, ',', ' OR '), ' OR_OR ', ' OR '), 'OR  OR', ' OR '), 'OR   OR', ' OR ');
             END CATCH;
			
/*
		   
--			 SELECT @str = (Select Distinct  SearchString from RequirementSearchString WITH(NOLOCK) 
--			 Where RequirementID =	 @RequirementID 
--and Len(SearchString)  = (Select Max(Len(SearchString)) from RequirementSearchString WITH(NOLOCK) Where RequirementID =	 @RequirementID )) 
--			 --STUFF((Select Distinct  ' ' + SearchString from RequirementSearchString WITH(NOLOCK) Where RequirementID = @RequirementID  ORDER BY 1 DESC for xml path('')),1,1,'') 

--				Select @Str =  '(' + @Str + ') or ' + REPLACE(REPLACE(REPLACE(JobTitleText, ' ', ' OR '), '/', ' OR '), '-', ' OR ')    + '' from JobTitleMaster WITH(NOLOCK) Where JobTitleID in (Select JobTitleID from RequirementMaster WITH(NOLOCK) Where Requiremen
tID  = @RequirementID)
				
SELECT @Str  = '("'+ JTW.JobTitleText +'")' +
						(Select STUFF( (Select DISTINCT  '" OR "' +SkillName from SkillMaster SM with(NOLOCK) Where  charindex(' '+Rtrim(Ltrim(sm.Skillname))+',' , RM.RequirementJobDescription) > 1 or charindex(' '+Rtrim(Ltrim(sm.Skillname))+' ' , RM.RequirementJobDescript
ion) > 1  for XML PATH('')),1,1,'')) + '"'
					from RequirementMaster RM WITH(NOLOCK) 
					LEFT JOIN JobTitleMaster JTW WITH(NOLOCK) ON JTW.JobTitleID = RM.JobTitleID
					WHERE RM.RequirementID =  @RequirementID

					call nai lagto
	
	*/

             --Select @Str = dbo.udf_ProperStringforFullTextSearch(@str);
             --SET @Str =(Select Concat(@Str,' OR ( "', MandatorySkill1 , '" OR "', MandatorySkill2, '" OR "', MandatorySkill3 , '" OR "', MandatorySkill4, '")' ) 
             --	from RequirementSkill WITH(NOLOCK) Where RequirementID  = @RequirementID)
             --Select @str
             --Select @Str = REPLACE(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(@str)),' ', ' OR '),',', ' OR '),' OR_OR ',' OR '),'OR  OR',' OR ');
             --Select @Str = Stuff((select ' OR '+ data from dbo.split(@str,' OR ') where  Len(data) > 2 for xml path('')),1,3,'')
             --SELECT @str 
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
                 --ORDER BY ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) ASC
                 --,cm.CreatedDate,cm.ModifiedDate DESC;
                 --   union all 
                 --   SELECT top 10000
                 --	cm.CandidateID,
                 --			  CR.ResumeContent AS ResumeText,
                 --			  LastUpdate =(datediff(month,cm.ProfileUpdatedOn,getdate())),
                 --			  ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) Miles
                 --FROM [dbo].CandidateMaster CM WITH (NOLOCK)
                 --	INNER JOIN [dbo].[CandidateContactTxn] CCR WITH (NOLOCK) ON CM.CandidateID = CCR.CandidateID
                 --	INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCR.AddressID
                 --	INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
                 --	LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                 --WHERE cm.CompanyID = 1
                 --	 AND (CAST(cm.ModifiedDate AS DATE) > DATEADD(month, -72, GETDATE())
                 --	      OR CAST(cm.CreatedDate AS DATE) > DATEADD(month, -72, GETDATE()))
                 --	 AND ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) <= @MILES
                 --AND NOT EXISTS
                 --(
                 --    SELECT 1
                 --    FROM CandidateFlag CF WITH (NOLOCK)
                 --    WHERE CF.FlagID IN(8, 11, 14)
                 --    AND CF.CandidateID = CM.CandidateID
                 --)
                 --   AND contains(cr.ResumeContent, @Str)
                 ----AND NOT EXISTS
                 ----(
                 ----    SELECT 1
                 ----    FROM Beta_vw_HiredCandidateList hc WITH (NOLOCK)
                 ----    WHERE hc.CandidateID = CM.CandidateID
                 ----)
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


CREATE PROCEDURE [dbo].[Usp_Service_Daily_Candidate_Register]         
        
/*        
 Author  : Shailesh Desai       
 Update date : 04/08/2025      
 Description : Get Support Agency Register list details Company ID 14      
  Parameters : Exec [Usp_Service_Daily_Candidate_Register]   1,500,2,N'2015-07-01',N'2016-07-30'         
----------------------------------------------------------------------------------------------------          
*/        
        
AS        
      BEGIN    
         BEGIN TRY    
             --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
             SET NOCOUNT ON;    
             DECLARE @StartDate DATETIME= NULL -- '2016-01-01 00:00:00.000'    
             , @EndDate DATETIME= NULL; -- '2016-12-01 00:00:00.000'    
    
             IF(@StartDate IS NULL)    
                 BEGIN    
                     SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()));    
                 END;    
             IF(@EndDate IS NULL)    
                 BEGIN    
                     SET @EndDate = GETDATE();    
                 END;    
             SELECT company.CompanyName AS [Supplier],    
                    ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), EMAIL) AS Name,    
                    CM.Email,    
                    --ISNULL(CityM.CityName, '')+', '+ISNULL(SM.StateShortName, '')+' '+ISNULL(ZM.ZIPCode, '') AS Address,    
      ISNULL(CityM.CityName + ', ', '') +    
     ISNULL(SM.StateShortName + ' ', '') +    
     ISNULL(ZM.ZIPCode, '') +    
     CASE    
      WHEN CityM.CityName IS NULL AND SM.StateShortName IS NULL AND ZM.ZIPCode IS NULL THEN ISNULL(CountryM.CountryName, '')    
      ELSE ''    
     END AS Address,    
                    Home = CASE    
                               WHEN cm.Home IS NOT NULL    
                               THEN CASE    
                                        WHEN CHARINDEX('-', cm.Home) <= 0    
                                        THEN STUFF(STUFF(cm.Home, 4, 0, '-'), 8, 0, '-')    
                                        ELSE cm.Home    
                                    END    
                           END,    
                    Mobile = CASE    
                                 WHEN cm.Mobile IS NOT NULL    
                                 THEN CASE    
                                          WHEN CHARINDEX('-', cm.Mobile) <= 0    
                                          THEN STUFF(STUFF(cm.Mobile, 4, 0, '-'), 8, 0, '-')    
                                          ELSE cm.Mobile    
                                      END    
                             END   ,     
                    --,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL     
                    -- LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID    
                    -- WHERE CRL.CandidateID = CM.CandidateID    
                    -- FOR XML PATH ('')),1,2,'')    
                    --,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL     
                    -- LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID     
                    -- WHERE CRL.CandidateID = CM.CandidateID    
                    -- FOR XML PATH ('')),1,2,'')    
                    --,Skills=STUFF((    
                    --SELECT ', ' + sm.SkillName    
                    --FROM SkillMaster SM WITH (NOLOCK)    
                    -- INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID    
                    -- INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID    
             -- INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID    
                    -- WHERE CR.CandidateID = Cm.CandidateID    
                    -- FOR XML Path('')    
                    -- ), 1, 1, '')     
                    --,cand.SubmissionHistory     
                    CM.CreatedDate,    
     CM.CandidateID    
             FROM CandidateMaster CM WITH (NOLOCK)    
                  INNER JOIN CompanyMaster company WITH (NOLOCK) ON company.CompanyID = cm.CompanyID    
                  LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID    
                  LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID    
                  LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.addressID = CCT.addressID    
                  LEFT JOIN Zipcodemaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.zipcodeID    
                  LEFT JOIN CityMaster CityM WITH (NOLOCK) ON CityM.CityID = ZM.CityID    
                  LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CityM.StateID    
      LEFT JOIN CountryMaster CountryM WITH(NOLOCK) ON CountryM.CountryID = ISNULL(AM.CountryID,CM.CountryID)    
             --LEFT OUTER JOIN (    
             -- SELECT s.CandidateID    
             --  ,COUNT(1) AS SubmissionHistory    
             -- FROM Selection S WITH (NOLOCK)    
             --  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID    
             -- WHERE ms.ActionTaken >= 3    
             -- GROUP BY s.CandidateID    
             -- ) AS cand ON cand.CandidateID = CM.CandidateID    
             WHERE CAST(CM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)    
                   AND NOT EXISTS    
             (    
                 SELECT CandidateID    
                 FROM vw_FlagCandidateList WITH (NOLOCK)    
                 WHERE CandidateID = CM.CandidateID    
             )    
    AND CM.CreatedBy = 1 -- added by Vaibhavi Raval on 29 July 2021 for portal registration : CAB#5281   
 AND company.CompanyID = 14  
             ORDER BY company.CompanyID ASC;    
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO


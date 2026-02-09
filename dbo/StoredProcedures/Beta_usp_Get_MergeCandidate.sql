CREATE PROCEDURE [dbo].[Beta_usp_Get_MergeCandidate]  
--======================================================  
-- Author  : Ravisha Joshi  
-- Updated On : 11 Mar 2024  
-- Description : Fetch Basic Details for Duplicate Candidates  
-- Parameters :   
/*  
    Exec [Beta_usp_Get_MergeCandidate]   
    @CandidateId  = 1      
  
    Exec [Beta_usp_Get_MergeCandidate] 1  
--==================================================================*/  
/*          
Change History ----------------------------------------------------------------------------          
SrNo.	Changed by			Changed Date        Desc.          
1		Brijesh Dixit		17-Jan-2025         CAB 11220  
2		Brijesh Dixit		3-Jan-2025			CAB 11220 - enhancement  
3		Ravisha				20-May-2025			Search duplicate within same companyid   
*/   
@CandidateId INT = 0    
AS  
BEGIN  
 BEGIN TRY  
  BEGIN  
   SET NOCOUNT ON;    
       
   --=========================================    
   DECLARE @TalenShowCaseFlag int = 27 --as per production data  
     --DECLARE @RoleID INT = (SELECT RoleID FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID)  
       
     ----Delete Temp if Exists  
     IF OBJECT_ID('tempdb..#Candidate') IS NOT NULL  
      BEGIN  
       DROP TABLE #Candidate  
      END  
     IF OBJECT_ID('tempdb..#CandidateS') IS NOT NULL  
      BEGIN  
       DROP TABLE #CandidateS  
      END   
   IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL  
    BEGIN  
     DROP TABLE #tmpZip  
    END      
    
     CREATE TABLE #CandidateS(CandidateID INT)  
     
    
     -----==============Insert into Search Query log Table.==================================================  
     --DECLARE  @SearchQueryLogIdVal TABLE (SearchQueryLogId INT)  
    
     --INSERT INTO @SearchQueryLogIdVal(SearchQueryLogId)   
     --EXEC [dbo].[usp_IU_SearchQueryLog]   
     -- @SearchQueryLogId  = 0,  
     -- @StoredProcName  = 'Beta_usp_Candidate_BasicDetails',  
     -- @SearchString = @SearchString,  
     -- @UserID = @UserID  
     
         
     --==============Insert into Temp Table.==================================================  
     
   DECLARE @MobilePhoneNumber varchar(255)= (Select Mobile from CandidateMaster  WITH (NOLOCK)  WHERE CandidateId = @CandidateId)  
   ,@HomePhoneNumber varchar(255)= (Select Home from CandidateMaster  WITH (NOLOCK)  WHERE CandidateId = @CandidateId)  
   ,@WorkPhoneNumber varchar(255)= (Select Work from CandidateMaster  WITH (NOLOCK)  WHERE CandidateId = @CandidateId)  
   ,@Address1 varchar(200), @Address2 varchar(200), @ZipCodeID INT, @CountryID INT  
      
    SELECT @Address1 = Address1,  
     @Address2 = Address2,  
     @ZipCodeID = ZIPCodeID,  
     @CountryID = CountryID  
    FROM Beta_vw_AddressDetail ad WITH(NOLOCK)  
    INNER JOIN CandidateContactTxn cct WITH(NOLOCK) ON cct.AddressID = ad.AddressID  
    WHERE CandidateID = @CandidateId  
                
   -- Search By Email     
     INSERT INTO  #CandidateS( CandidateID)    
     select DISTINCT CandidateID FROM CandidateMaster CBS WITH (NOLOCK)    
          WHERE Email IS NOT NULL AND Email <> '' AND Email = (Select Email from CandidateMaster  WITH (NOLOCK) WHERE CandidateId = @CandidateId AND CompanyID = CBS.CompanyID)  
         AND CandidateID <> @CandidateId   
              
   INSERT INTO  #CandidateS( CandidateID)   
    SELECT   CandidateID FROM CandidateAdditionalEmail CBS WITH (NOLOCK)    
          WHERE AdditionalEmail IS NOT NULL AND AdditionalEmail <> '' AND  
          AdditionalEmail = (Select Email from CandidateMaster  WITH (NOLOCK) WHERE CandidateId = @CandidateId)   
         AND CandidateID <> @CandidateId  
          
   ----Search By Phone Number  
   --IF ((@MobilePhoneNumber IS NOT NULL AND @MobilePhoneNumber <> '') OR (@HomePhoneNumber IS NOT NULL AND @HomePhoneNumber <> '')  
   --   OR (@WorkPhoneNumber IS NOT NULL AND @WorkPhoneNumber <> ''))  
   --BEGIN  
   -- INSERT INTO  #CandidateS( CandidateID)    
   --    select DISTINCT CandidateID FROM CandidateMaster CBS WITH (NOLOCK)    
   --        WHERE (Mobile IN (@MobilePhoneNumber,@HomePhoneNumber,@WorkPhoneNumber)  
   --       OR Home IN (@MobilePhoneNumber,@HomePhoneNumber,@WorkPhoneNumber)  
   --       OR Work IN (@MobilePhoneNumber,@HomePhoneNumber,@WorkPhoneNumber))  
   --       AND CandidateID <> @CandidateId  
   --END         
     
   ----Search by SSN  
   --  INSERT INTO  #CandidateS( CandidateID)    
   --  select DISTINCT CandidateID FROM CandidateMaster CBS WITH (NOLOCK)    
   --       WHERE SSN = (SELECT SSN FROM CandidateMaster  WITH (NOLOCK)  WHERE CandidateID = @CandidateId)  
   --     AND CandidateID <> @CandidateId AND SSN IS NOT NULL AND SSN <> ''  
     
     
   --Search by Address  
   --IF ((@Address1 IS NOT NULL AND @Address1 <> '') OR (@Address2 IS NOT NULL AND @Address2 <> ''))  
   --BEGIN  
   -- INSERT INTO  #CandidateS( CandidateID)    
   --   select DISTINCT CandidateID FROM CandidateContactTxn CCT WITH (NOLOCK)   
   --      INNER JOIN Beta_vw_AddressDetail ad WITH(NOLOCK) ON CCT.AddressID = ad.AddressID  
   --        WHERE (ad.Address1 LIKE '%' + @Address1 + '%'   
   --      OR ad.Address1 LIKE '%' + @Address2 + '%'  
   --      OR ad.Address2 LIKE '%' + @Address1 + '%'   
   --      OR ad.Address2 LIKE '%' + @Address2 + '%')  
   --      AND ZIPCodeID = @ZipCodeID  
   --      AND CountryID = @CountryID  
   --      AND CandidateID <> @CandidateId   
   --END       
     
   --  IF EXISTS (SELECT DISTINCT CandidateID FROM #CandidateS)  
   --BEGIN  
   --  --Insert the candidate itself  
   --  INSERT INTO  #CandidateS(CandidateID) VALUES (@CandidateId);  
   --END  
   --====================================================================  
   --Delete Temp if Exists  
     
   IF OBJECT_ID('tempdb..#FinalCandidateList') IS NOT NULL  
    BEGIN  
     DROP TABLE #FinalCandidateList  
    END   
    CREATE TABLE #FinalCandidateList (ID INT IDENTITY(1,1) PRIMARY KEY, CandidateID INT, TotalCNT INT)    
   ----==================================================================  
   --Select * FROM #CandidateS tt  
  
   --REMOVE Duplicate     
      
   ;WITH CandidateIDs  AS   
   (  
    SELECT DISTINCT tt.CandidateID   
    FROM #CandidateS tt    
   ),CList as(  
    Select C.CandidateID, Count(1) OVER() as TotalCNT  
     from CandidateIDs C  
      LEFT JOIN candidateCONtacttxn CCT1 WITH (NOLOCK) ON C.CandidateID = CCT1.candidateID      
      LEFT JOIN Beta_vw_AddressDetail AM1 WITH (NOLOCK) ON AM1.addressID = CCT1.addressID  
    WHERE NOT EXISTS  
         (Select 1 from CandidateFlag CF WITH (NOLOCK)    
        WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID=C.CandidateID  
         )  
    )  
   INSERT INTO #FinalCandidateList(CandidateID, TotalCNT)  
   Select CC.CandidateID, CC.TotalCNT FROM CList CC  
   INNER JOIN CandidateMaster CM1 WITH (NOLOCK) ON CC.CandidateID = CM1.CandidateID  
   ORDER BY CM1.ProfileUpdatedOn  DESC      
   --OFFSET @FirstRec Rows  
   --FETCH NEXT @PageSize Rows ONLY  
   --OPTION (RECOMPILE);    
  
  
    --Select * from #FinalCandidateList  
    ---==================================================================   
      
   SELECT  CM.CandidateID  
    ,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName      
    ,AM.ZIPCode  
    ,AM.MainAddress  
    ,CM.Email  
    --,CM.Home  
    --,CM.Mobile      
    --,CM.Work  
    ,Home=CASE WHEN CF.candidateID>0 THEN  'XXX-XXX-' + RIGHT(CM.Home,4) ELSE CM.Home END  
    ,Mobile=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Mobile,4) ELSE CM.Mobile END  
    ,Work=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Work,4) ELSE CM.Work END  
      
    ,CM.CreatedDate  
    ,cand.SubmissionHistory  
    ,cndFLAGS.IsHotListed  
    ,cndFLAGS.IsDNC  
    ,CM.VerifiedByEmail  
    ,cm.ProfileUpdatedOn  
    ,CJT.JobTypes AS JobType  
    ,cm.Relocation  
    ,vm.VisaName  
    ,TotalYears = (Select top 1 TotalYears from ResumeExperiences RE WITH (NOLOCK)   
        LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID  
         Where RE.ResumeID = CR.ResumeID Order by ExperienceDetailID ASC)  
    ,cs.MinSalary  
    ,cs.MaxSalary  
    ,CandidateSkills=STUFF((  
     SELECT ', ' + sm.SkillName  
     FROM SkillMaster SM WITH (NOLOCK)  
      INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID  
      INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID  
      INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID  
     WHERE CR.CandidateID = Cm.CandidateID        
     FOR XML Path('')  
     ), 1, 1, '')  
    ,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL WITH (NOLOCK)   
     LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID  
      WHERE CRL.CandidateID = ttt.CandidateID  
      FOR XML PATH ('')),1,2,'')  
    ,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL WITH (NOLOCK)   
     LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID   
      WHERE CRL.CandidateID = ttt.CandidateID  
      FOR XML PATH ('')),1,2,'')  
    ,TestName  
    ,QuestionsCorrect  
    ,ElapsedTime  
    ,PercentCorrect  
    ,PercentileRanking  
    ,GlobalAverage  
    ,CandidateLoc=CONCAT( AM.Latitude, ',',AM.Longitude)  
    --,RequirmentLoc=CONCAT( @OLat,',',@OLong )  
    --,Miles=ROUND(ISNULL(zip.Miles,0), 2)  
    --,Miles   
    ,TotalCNT AS TotalCount   
    ,Flags.IsTalentShowcase  
    ,CM.IsRAR  
    ,CP.PortalNameID,  
    Flags.UnSubscribedSMS     
    FROM #FinalCandidateList  ttt   
    INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID  
    LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID  
    LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID      
    LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID  
    LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON CP.CandidateID = CM.CandidateID  
    --LEFT JOIN #tmpZip zip ON zip.ZIPCodeID=AM.ZIPCodeID  
    LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID  
    LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID  
    --LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID  
    --LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID  
    --LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID  
    LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID  
    LEFT JOIN dbo.Beta_vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID  
    LEFT JOIN Beta_vw_Candidate_Flags Flags ON Flags.CandidateID=CM.CandidateID    
    LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)  
     ON CF.CandidateID = ttt.CandidateID  
    LEFT OUTER JOIN ( SELECT s.CandidateID ,COUNT(1) AS SubmissionHistory  
      FROM Selection S WITH (NOLOCK)  
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID  
      WHERE ms.ActionTaken>=3  
      GROUP BY s.CandidateID  
     ) AS cand ON cand.CandidateID = CM.CandidateID  
    LEFT JOIN (SELECT CandidateID  
       ,SUM(CASE WHEN cfg.Flagid=5 THEN 1 ELSE 0 END) IsHotListed  
       ,SUM(CASE WHEN cfg.Flagid=14 THEN  1 ELSE 0 END) IsDNC  
       ,SUM(CASE WHEN cfg.Flagid=27 THEN  1 ELSE 0 END) IsTalentShowcase  
      FROM CandidateFlag cfg WITH (NOLOCK)  
                        WHERE  cfg.FlagID IN( 5,14,27)   
      GROUP BY cfg.CandidateID  
      ) cndFLAGS on FLAGS.CandidateID=cm.CandidateID  
    LEFT OUTER JOIN ( --addedd for Kenexa result visual display      
     SELECT CandidateID, TestName,QuestionsCorrect,ElapsedTime,PercentCorrect,PercentileRanking,GlobalAverage  
      ,ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY TestDate DESC) AS row_num  
      FROM CandidateTestResult WITH(NOLOCK)  
     ) AS KenexaResult  
      ON KenexaResult.row_num = 1  
      AND cm.CandidateID = KenexaResult.CandidateID --end for Kenexa result visual display    
    ORDER BY ttt.CandidateID;  
        
  
   DROP TABLE #CandidateS  
   DROP TABLE #FinalCandidateList  
  
  
  
   SET NOCOUNT OFF;  
  END  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
  
     
  IF OBJECT_ID('tempdb..#FinalCandidateList') IS NOT NULL  
  BEGIN  
   DROP TABLE #FinalCandidateList  
  END   
  IF OBJECT_ID('tempdb..#CandidateS') IS NOT NULL  
    BEGIN  
     DROP TABLE #CandidateS  
    END         
     
  
 END CATCH;  
END

GO


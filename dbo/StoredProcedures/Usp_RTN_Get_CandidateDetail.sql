CREATE PROCEDURE [Usp_RTN_Get_CandidateDetail]   
  
/*  
Author   : SANDIP PATEL  
Created ON.  : 05/01/2018  
Description  : Candidate Master info for individual candidate profile details for RTN app.  
Parameter   : EXEC [Usp_RTN_Get_CandidateDetail] @CandidateID = 1  
    EXEC [Usp_RTN_Get_CandidateDetail] 1253451  
    EXEC [Usp_RTN_Get_CandidateDetail] @CandidateID=1308848, @Email=N'chowsonya@yahoo.com'  
--------History ----------------  
Name  Date   Description  
Toseef      07/04/2023      Added output parameter Country CAB-9157  
Toseef  22-Dec-2023  Added profile progress   
Toseef  20-Feb-2024  Added @ClientName  
Toseef  22-Mar-2024  Added @TimeCardID  
-- =============================================  
*/  
--DECLARE  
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
  
             /*Get Profile Image URL*/  
  
             DECLARE @ProfileSiteURL VARCHAR(200)= NULL;  
             SELECT @ProfileSiteURL = URLName  
             FROM WebsiteURL  WITH(NOLOCK)  
             WHERE URLID = 1;  
       
             /*Get Profile Image URL*/  
  
             /*Get Resume URL*/  
  
             DECLARE @ResumeSiteURL VARCHAR(200)= NULL;  
             SELECT @ResumeSiteURL = URLName  
             FROM WebsiteURL  WITH(NOLOCK)  
             WHERE URLID = 2;  
       
             /*Get Resume  URL*/  
  
      DECLARE @ProfileProgress INT= 0;  
             IF EXISTS  
             (  
                 SELECT 1  
                 FROM CandidateMaster WITH (NOLOCK)  
                 WHERE CandidateID = @CandidateID  
             )  
                 BEGIN  
                     SET @ProfileProgress = @ProfileProgress + 15;  
                 END;  
             IF EXISTS  
             (  
                 SELECT 1  
                 FROM CandidateProfileImage WITH (NOLOCK)  
                 WHERE CandidateID = @CandidateID  
             )  
                 BEGIN  
                     SET @ProfileProgress = @ProfileProgress + 10;  
                 END;  
             IF EXISTS  
             (  
                 SELECT 1  
                 FROM SubmissionResume WITH (NOLOCK)  
                 WHERE CandidateID = @CandidateID AND IsActive = 1  
             )  
                 BEGIN  
                     SET @ProfileProgress = @ProfileProgress + 25;  
                 END;  
             IF EXISTS  
             (  
                 SELECT 1  
                 FROM CandidateResume SR WITH (NOLOCK)  
                      INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = SR.ResumeID  
                      INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillsID = RS.SkillsID  
                      INNER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID  
                 WHERE CandidateID = @CandidateID  
             )  
                 BEGIN  
                     SET @ProfileProgress = @ProfileProgress + 25;  
                 END;  
             IF EXISTS  
             (  
                 SELECT 1  
                 FROM CandidateResume SR WITH (NOLOCK)  
                      INNER JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = SR.ResumeID  
                      INNER JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID  
                 WHERE CandidateID = @CandidateID  
             )  
                 BEGIN  
                     SET @ProfileProgress = @ProfileProgress + 15;  
                 END;  
             IF EXISTS  
             (  
                 SELECT 1  
                 FROM CandidatePastEmployment WITH (NOLOCK)  
                 WHERE CandidateID = @CandidateID and IsActive = 0  
             )  
                 BEGIN  
                     SET @ProfileProgress = @ProfileProgress + 10;  
                 END;  
      
  
  
      DECLARE @StartdateForNextYearEnrollement varchar(15),@EndDateForNextYearEnrollment varchar(15)  
    DECLARE @StartdateForCurrYearEnrollement varchar(20),@EndDateForCurrYearEnrollment varchar(20)  
    DECLARE @CurrYear INT,@DaysDiff INT,@Nextyear INT  
  
    SET @CurrYear =  CAST(DATEPART(YEAR,GETDATE()) as INT)  
  
    SET @StartdateForCurrYearEnrollement = CAST( @CurrYear as varchar) +'/'+ '01'+'/'+'01'   
    SET @EndDateForCurrYearEnrollment = CAST( @CurrYear as varchar) +'/' +'12'+'/'+'08'  
       
  
  
             SELECT TOP 1 cand.CandidateID,  
                          cand.FirstName,  
                          cand.LastName,  
                          cand.Email,  
                          REPLACE(ISNULL(cand.Mobile, ''),'null','') Mobile,  
                          cand.[Address],  
                          cand.ZipCode,  
                          cand.CountryID,  
                          cand.CountryName,  
                          ISNULL(SR.ResumeID,0) AS ResumeID,  
                          SR.[FileName] AS ResumeFileName,  
                          SR.FileExtension AS ResumeFileExtension,  
                          SR.FileType AS ResumeFileType,  
                         -- SR.FileContent AS ResumeFileContent,  
                          ISNULL(CPI.CandidateProfileImageID,0) AS CandidateProfileImageID,  
                          CPI.[FileName] AS ProfileFileName,  
                          CPI.FileExtension AS ProfileFileExtension,  
                          CPI.FileType AS ProfileFileType,  
                          -- CPI.FileContent AS ProfileFileContent,  
                          CONVERT( NUMERIC(5, 2), ed.TotalYears) AS TotalYears,  
                          CONVERT( NUMERIC(5, 2), ed.USExperience) AS USExperience,  
                          ed.Notes,  
                          ISNULL(CS.MinSalary,0) AS MinSalary,  
                          ISNULL(CS.MaxSalary,0) AS MaxSalary,  
                          ISNULL(CS.IsNegotiable,0) AS IsNegotiable,  
                          ISNULL(CS.PayRateTypeID,0) AS PayRateTypeID,  
                          PRT.PayRateTypeText,  
                          CASE WHEN CPI.CandidateID IS NOT NULL THEN  
      CONVERT( VARCHAR(200), @ProfileSiteURL) + RTRIM(LTRIM(STR(@CandidateID)))   
        ELSE NULL END [ProfileImageURL],  
                          CASE WHEN CR.CandidateID IS NOT NULL THEN   
      CONVERT( VARCHAR(200), @ResumeSiteURL) + RTRIM(LTRIM(STR(sr.ResumeID)))   
      ELSE NULL END [ResumeFileURL],  
      @ProfileProgress AS ProfileProgress,  
     IsHired = (CASE WHEN Exists (Select 1 from vw_HiredCandidateList  WITH (nolock) Where CandidateID = Cand.CandidateID) THEN 1 ELSE 0 END),  
                    IsTimesheetPunchEnabled = 0 /*(  
                        CASE WHEN Exists (  
                            -- Select 1 from vw_Hired  
                            --     Where CandidateID = @CandidateID   
                                Select IsTimeCardEnabled from TimeCardClient TCC WITH (nolock) WHERE TCC.ClientID = CCC.ClientID  
                            ) THEN 1 ELSE 0 END  
                        )*/,  
      CP.ProfileUrl,  
      IsOn  = ISNULL((Select top 1 IsOn from CandidateNotificationOnOff WITH(NOLOCK) WHERE CandidateID = @CandidateID ),0),  
      IsCallBack = ISNULL(cf.CandidateFlagID, 0),  
                    ISNULL((Select top 1 EmploymentMasterID from EmploymentMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID ),NULL) AS EmploymentMasterID,  
      IsOnbaording = (  
      CASE WHEN Exists (  
      SELECT 1  
        FROM Selection S WITH (NOLOCK)   
         INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
         INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID  
         INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
         INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.selectionID = s.selectionID  
                    AND SS.actionid = Ms.ActionTaken  
        WHERE Ms.ActionTaken = 7  
          AND SS.Actionid = 7  
          AND S.CandidateID = @CandidateID  
          AND OAM.HiringStatusID = 1   
        ) THEN 1 ELSE 0 END  
      ),  
      OnBoardingRequirements =   
      (  
        SELECT STUFF((SELECT ','+ CAST(S.RequirementID AS VARCHAR(15))  
        FROM Selection S WITH (NOLOCK)   
         INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
         INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID  
         INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
         INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.selectionID = s.selectionID  
                    AND SS.actionid = Ms.ActionTaken  
        WHERE Ms.ActionTaken = 7  
          AND SS.Actionid = 7  
          AND S.CandidateID = @CandidateID  
          AND OAM.HiringStatusID = 1 FOR XML PATH('')),1,1,'')  
      ),  
      IsBenefits = (  
         CASE WHEN Exists (  
         SELECT 1  
         FROM Selection S WITH (NOLOCK)  
         INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
         LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
         LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID  
         LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID  
         LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID  
         LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID  
         LEFT JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID = EPS.EmploymentOATXNID  
         LEFT OUTER JOIN (  
         SELECT EmploymentOATXNID,EmploymentExpectedEndDate,  
           RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank  
           FROM EmploymentEnd  
         ) a ON a.EmploymentOATXNID = EOAT.EmploymentOATXNID AND destrank=1  
         LEFT JOIN EmploymentHealthInsurance EHI  WITH (NOLOCK) ON EHI.EmploymentOATXNID = EPS.EmploymentOATXNID  
         WHERE EPS.EmploymentProjectStatusMasterID IN (1,10,11)  
         AND HSM.HiringStatusID = 2 AND S.CandidateID = @CandidateID  
         AND ((( DATEDIFF(Day, E.EmploymentStartDate, GETDATE()) > 90)    
          and (a.EmploymentExpectedEndDate > GETDATE() OR a.EmploymentExpectedEndDate is null))  
          OR (EHI.IsInsured = 1))  
         ) THEN 1 ELSE 0 END  
        ),  
    SelectionID = (SELECT S.SelectionID  
   FROM Selection S WITH (NOLOCK)  
   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
   LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
   LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID  
   LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID  
   LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID  
   LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID  
   LEFT OUTER JOIN (  
     SELECT EmploymentOATXNID,EmploymentExpectedEndDate,  
     RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank  
     FROM EmploymentEnd    
     ) a ON a.EmploymentOATXNID = EOAT.EmploymentOATXNID AND destrank=1  
   WHERE EPS.EmploymentProjectStatusMasterID  IN (1,10,11)  
   AND HSM.HiringStatusID = 2 AND S.CandidateID = @CandidateID  
   AND (a.EmploymentExpectedEndDate > GETDATE() OR a.EmploymentExpectedEndDate is null))  
      
  
        ,IsIdentifor = ISNULL((Select top 1 IsIdentifor from CandidateNotificationOnOff WITH(NOLOCK) WHERE CandidateID = @CandidateID ),0),  
        IsTwoFactorON = (CASE WHEN EXISTS (SELECT 1 FROM CandidateTwoFactorAuthentication CT WITH(NOLOCK)   
                                   WHERE CT.CandidateID = Cand.CandidateID AND CT.IsActivate = 1)THEN 1 ELSE 0 END)   
                           
     ,EmailOut = (Select Count(1) from EmailToCandidate EC With(Nolock)   
       INNER JOIN EmailToCandidateTxn S With(Nolock) ON S.EmailToCandidateID = EC.EmailToCandidateID  
       where S.CandidateID = @CandidateID   
     )  
     ,ccc.EmploymentType   
     ,ccc.ConsultantType  
     ,ccc.HiredDate  
                    ,ccc.ClientName  
                    ,ccc.ClientID  
     ,CASE WHEN @EndDateForCurrYearEnrollment > GETDATE() THEN 1 else 0 END IsCurrentYearBenefits  
                    ,TCM.TimecardID as TimeCardID  
    FROM vw_CandidateBasicDetail cand WITH (nolock)  
                  LEFT JOIN SubmissionResume SR WITH (nolock) ON SR.CandidateID = cand.CandidateID and SR.IsActive = 1  
                  LEFT JOIN CandidateProfileImage CPI WITH (nolock) ON CPI.CandidateID = cand.CandidateID  
                  LEFT JOIN CandidateResume cr WITH (nolock) ON CR.CandidateID = cand.CandidateID  
                  LEFT JOIN ResumeExperiences re WITH (nolock) ON re.ResumeID = cr.ResumeID  
                  LEFT OUTER JOIN ExperienceDetail ed WITH (nolock) ON ed.ExperiencesID = re.ExperiencesID  
                  LEFT OUTER JOIN CandidateSalary CS WITH (nolock) ON CS.CandidateID = CR.CandidateID  
                  LEFT OUTER JOIN PayRateTypeMaster PRT WITH (nolock) ON PRT.PayRateTypeID = CS.PayRateTypeID  
                  LEFT JOIN CandidatePortal CP WITH (nolock) ON CP.CandidateID = cand.CandidateID  
         LEFT JOIN CandidateFlag CF  WITH (nolock) ON CF.CandidateID = cand.CandidateID and cf.FlagID = 20  
                  LEFT JOIN TimeCardMaster TCM WITH (nolock) ON TCM.MemberID = cand.CandidateID AND TCM.MemberTypeID = 1  
      LEFT JOIN   
      (SELECT s.CandidateID, RM.ClientID, c.ClientName, e.EmploymentType,ConsultantType=CASE WHEN  C.ClientID <>110 THEN 2 ELSE 1 END, ISNULL(E.EmploymentStartDate,  OfferAcceptedStartDate) HiredDate       
       FROM Selection S WITH (NOLOCK)  
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
       LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
       LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID  
       LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID  
       LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID  
       LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID  
       LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID  
       LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID  
       LEFT Join ClientMaster C with(NOLOCK) ON RM.ClientID=C.ClientID   
       WHERE EPS.EmploymentProjectStatusMasterID  IN (1,10,11)  
       AND HSM.HiringStatusID = 2  
      )ccc ON  ccc.CandidateID = cand.CandidateID  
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
             ORDER BY SR.CreatedDate DESC;  
  
            EXEC Usp_SC_JobSeeker_Get_ProfileCompletion @CandidateID  
   
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
             SELECT *  
             FROM DBO.UDF_GetSPStatusAndMessage(0, 15);  
         END CATCH;  
     END;

GO


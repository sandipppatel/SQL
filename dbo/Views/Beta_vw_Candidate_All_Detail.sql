    
    
CREATE VIEW [dbo].[Beta_vw_Candidate_All_Detail]    
AS    
       
     SELECT cand.CompanyID,    
            cand.CandidateID,    
            isnull(cand.FirstName, '')+' '+isnull(cand.LastName, '') AS CandidateName,    
            cand.FirstName,    
            cand.LastName,    
            cand.MiddleName,    
            cand.Prefix,    
            cand.SSN,    
            cand.Email,    
            cand.VerifiedByEmail,    
            cand.Relocation,    
    
            --cand.Home,    
            --cand.Mobile,    
            --cand.Work,    
   Home=CASE WHEN CF.candidateID>0 THEN  'XXX-XXX-' + RIGHT(cand.Home,4) ELSE --'48582345678'    
   cand.Home     
   END    
   ,Mobile=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(cand.Mobile,4) ELSE cand.Mobile END    
   ,Work=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(cand.Work,4) ELSE cand.Work END    
    
            ,cand.WorkExt,    
            cand.Fax,    
            cand.OtherPhoneNumber,    
            cand.IsRAR,    
            AdditionalInfo=CN.Notes,    
            Birthdate = CONVERT(VARCHAR, NULLIF(cand.Birthdate, ''), 101),    
            HRBirthdate = CONVERT(VARCHAR, NULLIF(cand.Birthdate, ''), 101),    
            ProfileUpdated = CONVERT(VARCHAR, NULLIF(cand.ProfileUpdatedOn, ''), 101),    
            cms.MarriageStatusTypeID,    
            cp.PortalNameID,    
            pnm.PortalNameText,    
            cp.PortalResumeID,    
            cp.PortalID,    
            AD.Address1,    
            AD.Address2,    
            AD.CityName,    
            AD.StateShortName,    
            AD.StateName,    
            AD.MainAddress,    
            AD.FullAddress,    
            ad.ZIPCode,    
            AD.AddressID,    
            AD.Latitude,    
            AD.Longitude,    
            --dcr.HTMLResumeContent,    
   HTMLResumeContent=CASE WHEN CF.candidateID>0 THEN  'This candidate is either NOT HIRE ABLE or HAS UNSUBSCRIBE in SOURCEPROS. Also, DO NOT CALL flag might be enable. This is the reason CANDIDATE RESUME is NOT DISPLAYED...' ELSE dcr.HTMLResumeContent END
  
    
            ,CreatedDate = CONVERT(      VARCHAR(12), NULLIF(cand.CreatedDate, ''), 101),    
            cr.ResumeLabel,    
            cr.ResumeID,    
            ed.TotalYears,    
            ed.USExperience,    
            ExperienceNotes = ed.Notes,    
            ed.ExperienceDetailID,    
            ed.ExperiencesID,    
            ed.ExperienceJobTitleID,    
            ed.JobTitleID,    
            ed.JobTitleText,    
            redu.CandidateEducationID,    
            redu.DegreeName,    
            redu.InstitutionName,    
            redu.PassingYear,    
            redu.EducationDetails,    
            redu.Major,    
            redu.Minor,    
            redu.IsGraduate,    
   redu.MedicalDegree,    
   InsAddress=redu.Address1,    
   InsZipcodeID=redu.ZIPCodeID,    
   InsFullAddress=insZip.MainAddress,    
   InsZipcode=insZip.ZIPCode,    
            cjsp.JobSearchPriorityID,    
            cjsp.CandidateJobSearchPriorityID,    
            cs.IsNegotiable,    
            cs.MaxSalary,    
            cs.MinSalary,    
            cs.PayRateTypeID,    
            cs.SalaryID,    
            PTM.PayRateTypeText,    
            cv.CandidateVisaID,    
            VisaExpiryDate = CONVERT(   VARCHAR(12), NULLIF(cv.VisaExpiryDate, ''), 101),    
            cv.VisaID,    
            VM.VisaName,    
            cv.VisaNote,    
   UM.DisplayUserName,    
            JobtypeTxn = STUFF(    
                              (    
                                  SELECT ','+STR(JobTypeID)    
                                  FROM dbo.CandidateJobtypeTxn WITH (NOLOCK)    
                                  WHERE CandidateID = cand.CandidateID    
                                  FOR XML PATH('')    
                              ), 1, 1, ''),    
            AdditionalEmails = STUFF(    
                                    (    
                                        SELECT ','+CONVERT( VARCHAR(1300), AdditionalEmail)    
                                        FROM dbo.CandidateAdditionalEmail WITH (NOLOCK)    
                                        WHERE CandidateID = cand.CandidateID    
                              FOR XML PATH('')    
                                    ), 1, 1, '')    
   ,CandidateFlagStatus=CF.candidateID     
   ,CountryShortName= lower(CNM.CountryShortName) --lower(AD.CountryShortName)    
   ,CFG.IsTalentShowcase     
   ,cand.EmployeeSID    
   ,ISNULL(cand.CountryID,1) AS CountryID    
   ,CPLT.CandidateJobLocationID    
   ,CNM.CountryName    
     FROM dbo.CandidateMaster cand WITH (NOLOCK)    
          LEFT JOIN dbo.CandidateMarriageStatus cms WITH (NOLOCK) ON CMS.CandidateID = cand.CandidateID    
          LEFT JOIN dbo.CandidatePortal cp WITH (NOLOCK) ON CP.CandidateID = cand.CandidateID    
          LEFT JOIN dbo.PortalNameMaster PNM WITH (NOLOCK) ON Pnm.PortalNameID = cp.PortalNameID    
          LEFT JOIN dbo.CandidateContactTxn cct WITH (NOLOCK) ON CCT.CandidateID = cand.CandidateID    
          LEFT JOIN dbo.Beta_vw_AddressDetail AD ON AD.AddressID = cct.AddressID    
          --LEFT JOIN dbo.DisplayCandidateResume dcr WITH (NOLOCK) ON DCR.CandidateID = cand.CandidateID    
    OUTER APPLY (  
    SELECT TOP 1 DisplayCandidateResumeID, HTMLResumeContent, CandidateID  
    FROM dbo.DisplayCandidateResume WITH (NOLOCK)  
    WHERE CandidateID = cand.CandidateID  
    ORDER BY DisplayCandidateResumeID DESC  
) dcr    
          --LEFT JOIN dbo.CandidateResume cr WITH (NOLOCK) ON cr.CandidateID = cand.CandidateID    
          --LEFT JOIN dbo.ResumeExperiences re WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID    
          --LEFT OUTER JOIN dbo.ExperienceDetail ed WITH (NOLOCK) ON ed.ExperiencesID = re.ExperiencesID    
    OUTER APPLY (  
    SELECT TOP 1   
        CR.ResumeID, CR.ResumeLabel  
    FROM dbo.CandidateResume CR WITH (NOLOCK)  
    WHERE CR.CandidateID = cand.CandidateID  
    ORDER BY CR.ResumeID DESC  
) cr    
OUTER APPLY (  
    SELECT TOP 1   
        ED.TotalYears, ED.USExperience, ED.Notes, JM.JobTitleText, EJT.ExperienceDetailID, RE.ExperiencesID  
  ,EJT.ExperienceJobTitleID, EJT.JobTitleID  
    FROM dbo.ResumeExperiences RE WITH (NOLOCK)  
    INNER JOIN dbo.ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID  
    LEFT JOIN dbo.ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID  
    LEFT JOIN dbo.JobTitleMaster JM WITH (NOLOCK) ON JM.JobTitleID = EJT.JobTitleID  
    WHERE RE.ResumeID = cr.ResumeID  
    ORDER BY ED.ExperienceDetailID DESC  
) ed    
OUTER APPLY (  
    SELECT TOP 1 RE.CandidateEducationID, RE.ZIPCodeID,  
 RE.DegreeName,    
            RE.InstitutionName,    
            RE.PassingYear,    
            RE.EducationDetails,    
            RE.Major,    
            RE.Minor,    
            RE.IsGraduate,    
   RE.MedicalDegree,    
   RE.Address1  
    FROM dbo.ResumeEducation RE WITH (NOLOCK)  
    WHERE RE.ResumeID = cr.ResumeID  
      AND ISNULL(RE.DegreeName, '') <> ''  
    ORDER BY RE.CandidateEducationID DESC  
) redu    
          --LEFT OUTER JOIN dbo.ExperienceJobTitle ejt WITH (NOLOCK) ON ejt.ExperienceDetailID = ed.ExperienceDetailID    
          --LEFT OUTER JOIN dbo.JobTitleMaster jm WITH (NOLOCK) ON jm.JobTitleID = ejt.JobTitleID    
          LEFT JOIN    
             (select ROW_NUMBER() OVER(Partition  by RE.ResumeID Order by CandidateEducationID DESC) SrNo,RE.ResumeID , RE.CandidateEducationID    
      FROM dbo.ResumeEducation RE WITH (NOLOCK) where RE.DegreeNAme <> '' and RE.DegreeNAme is not null    
   )redu1 ON redu1.ResumeID = cr.ResumeID and redu1.SrNo  = 1    
    LEFT JOIN dbo.CandidateJobSearchPriority cjsp WITH (NOLOCK) ON cjsp.CandidateID = cand.CandidateID    
          LEFT JOIN dbo.CandidateSalary cs WITH (NOLOCK) ON cs.CandidateID = cand.CandidateID    
          LEFT JOIN dbo.PayRateTypeMaster PTM WITH (NOLOCK) ON cs.PayRateTypeID = ptm.PayRateTypeID    
          LEFT JOIN dbo.CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = cand.CandidateID    
          LEFT JOIN dbo.VisaMaster vm WITH (NOLOCK) ON CV.VisaID = vm.VisaID    
    LEFT JOIN Beta_vw_ZipcodeDetail insZip WITH (NOLOCK) ON   insZip.ZIPCodeID=redu.ZIPCodeID    
    LEFT JOIN  (select  Notes,CandidateID,Row_Number()Over( partition by candidateID order by  CandidateNotesID asc)rowNum     
   FROM  CandidateNotes CNN WITH (NOLOCK)) CN ON CN.CandidateId=Cand.CandidateID AND RowNum=1     
    LEFT JOIN UserMaster UM WITH (NOLOCK) ON   UM.UserID = cand.CreatedBy    
    LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK) ON CF.CandidateID = cand.CandidateID    
    LEFT JOIN Beta_vw_Candidate_Flags CFG ON CFG.CandidateID = cand.CandidateID    
    LEFT JOIN [CandidatePreferedLocationTxn] CPLT ON CPLT.CandidateID = cand.CandidateID    
    LEFT JOIN CountryMaster CNM WITH (NOLOCK) ON   CNM.CountryID=cand.CountryID

GO


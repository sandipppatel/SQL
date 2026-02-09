      
          
CREATE PROCEDURE [dbo].[USP_SC_Get_CandidateProfile]           
/*          
Author   : Sunil Patel          
Created date : 25th April 2022          
Description  : Get candidate Profile          
Parameter  : EXEC [USP_SC_Get_CandidateProfile] 639315,9078,33579            
--==============================================          
--Change History          
--Sr,No         Name                   Date              CAB ID/Reason               Changes           
-- 1.   Anugrah Shrivastava   14 August 2023   Want to fetch skills from the original skilldetail table     Updated the select query to use SKillDetail table instead of CandidateSkillMaster          
-- 2.           Sunil Jadhav          18-oct-2023                 Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team           
-- 3.           Ravisha Joshi         24 Jun 2025                 Add Candidate Masked name           
-- =============================================      
  
  
EXEC USP_SC_Get_CandidateProfile 2789136, 12550, 129306  
  
*/          
 @ID INT = 0,          
@UserID INT = 0,          
@RequirementID INT = 0          
AS          
          
BEGIN          
  BEGIN TRY          
    SET NOCOUNT ON          
          
 --SET @UserID = (SELECT TOP 1 UserId FROM UserMaster WITH(NOLOCK)  WHERE UserEmail = (SELECT TOP 1 UserEmail from SourceAbled.dbo.UserMaster WITH(NOLOCK)  where UserId=@UserID))          
          
 Select(          
 Select (          
  Select (          
    Select  cand.CandidateID          
        ,cand.FirstName          
        ,cand.LastName          
        ,cand.MiddleName        
  --,ISNULL((SELECT            
  --   dbo.udf_GetCandidateNameForMasking(cand.CandidateID, @UserID, 0)),     
  --(UPPER((SELECT SUBSTRING(RTRIM(LTRIM(FirstName)), 0, 2))) +     
  --   SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-LEN(cand.CandidateID))) +     
  --   UPPER((SELECT SUBSTRING(RTRIM(LTRIM(LastName)), 0, 2)))) + CAST(cand.CandidateID AS VARCHAR))            
  -- AS CandidateNm    
   ,ISNULL(cand.CandidateCode,    
  (UPPER((SELECT SUBSTRING(RTRIM(LTRIM(cand.FirstName)), 0, 2))) +     
   SUBSTRING(CONVERT( VARCHAR(255), NEWID()), 0, (8-LEN(cand.CandidateID))) +     
   UPPER((SELECT SUBSTRING(RTRIM(LTRIM(cand.LastName)), 0, 2)))) + CAST(cand.CandidateID AS VARCHAR))    
   AS CandidateNm      
        ,cand.CandidateCode          
        ,cand.Email   
  ,IsCurrentHired =   
    CASE   
        WHEN (SELECT COUNT(0)   
              FROM Beta_vw_HiredCandidateList   
              WHERE CandidateID = cand.CandidateID) > 0 THEN 1   
        ELSE 0   
    END  
        ,cand.Relocation           
        ,CN.Notes          
        ,CONVERT(varchar,NULLIF(cand.ProfileUpdatedOn,'') ,101)  as 'ProfileUpdated'                   
        ,CONVERT(varchar,NULLIF(cand.CreatedDate,'') ,101)  as 'CandidateCreatedDate'          
         ,ut.UserFavouriteTxnID,          
      JSPM.JobSearchPriorityText,          
       CAVAL.AvailablityDate,AD.FullAddress,AD.AddressID,                 
       JobtypeTxnText = STUFF(          
                                          (          
                                              SELECT ','+JTM.JobTypeText          
                                              FROM dbo.CandidateJobtypeTxn CJT WITH (NOLOCK)          
                                                   INNER JOIN JobTypeMaster JTM WITH (nolock) ON JTM.JobTypeID = CJT.JobTypeID          
                                              WHERE CandidateID = cand.CandidateID          
                                              FOR XML PATH('')          
                                          ), 1, 1, ''),          
      ISNULL(Sel.SelectionID,0) SelectionID          
        ,isnull((select top 1  am.AddressID          
            ,ISNULL(am.Address1,'') as 'Address1'          
            ,ISNULL(am.Address2,'') as 'Address2'          
            ,zm.ZIPCodeID as 'ZIPCodeID'          
            ,ISNULL(zm.ZIPCode,'') as 'ZIPCode'          
     ,ISNULL(cm.CityName +',','') +isnull(sm.StateShortName +',','')+isnull(CNM.CountryShortName,'') as 'DisplayDetailAddress'          
         from CandidateContactTxn cct with (nolock)          
         inner join AddressMaster am with (nolock) on am.AddressID=cct.AddressID          
         inner join ZIPCodeMaster zm with (nolock) on zm.ZIPCodeID=am.ZIPCodeID          
         inner join CityMaster cm with (nolock) on cm.CityID=zm.CityID          
         inner join StateMaster sm with (nolock) on sm.StateID=cm.StateID          
         Inner Join CountryMaster CNM with (nolock) on CNM.CountryID = sm.CountryID          
        where cct.CandidateID=cand.CandidateID           
       for xml PATH(''), type          
         ),'')          
                 
      ,isnull((select top 1  CONVERT(varchar,NULLIF(cr.CreatedDate,'') ,101)  as 'CreatedDate'           
            ,cr.ResumeLabel          
            ,cr.ResumeID           
       from CandidateResume cr with (nolock)          
        where cr.CandidateID=cand.CandidateID           
      for xml PATH(''), type          
      ),'')           
     for xml PATH(''), type           
  )as 'CandidateInfo'              
    ,(Select isnull((select top 1 isnull((select top 1 ed.TotalYears           
                 ,ed.USExperience          
                 ,ed.Notes          
              ,ed.ExperienceDetailID          
              ,re.ExperiencesID          
             ,ejt.ExperienceJobTitleID          
              ,ejt.JobTitleID          
              ,jm.JobTitleText             
           from ResumeExperiences re  with (nolock)          
            left outer join ExperienceDetail ed  with (nolock)          
              on ed.ExperiencesID=re.ExperiencesID          
            left outer join ExperienceJobTitle ejt  with (nolock)          
              on ejt.ExperienceDetailID=ed.ExperienceDetailID          
            left outer join JobTitleMaster jm  with (nolock)          
              on jm.JobTitleID=ejt.JobTitleID          
              where  re.ResumeID=cr.ResumeID          
              for xml PATH(''), type          
            ),'') --as 'ResumeExperience'          
             ,isnull((select top 1 redu.CandidateEducationID          
                 ,redu.DegreeName as 'DegreeName'          
                 ,redu.InstitutionName          
                 ,redu.PassingYear          
                 ,redu.EducationDetails          
                ,redu.Major          
                ,redu.Minor          
                ,redu.IsGraduate          
                ,redu.Address1 as'InsAddress1'          
                ,zm.ZIPCode as'InsZIPCode'          
                ,redu.MedicalDegree as 'MedicalDegree'          
                ,concat(nullif(cm.CityName,''),+ ',' + sm.StateShortName,+ ',' + cnt.CountryShortName) as 'InsDisplayAddress'                          
             from ResumeEducation redu  with (nolock)          
            left outer join ZIPCodeMaster zm with (nolock) on zm.ZIPCodeID=redu.ZIPCodeID          
            left outer join CityMaster cm with (nolock) on cm.CityID=zm.CityID          
            left outer join StateMaster sm with (nolock) on sm.StateID=cm.StateID          
            left outer join CountryMaster cnt with (nolock) on cnt.CountryID=sm.CountryID          
            where redu.ResumeID=cr.ResumeID          
              for xml PATH(''), type          
            ),'') as 'ResumeEducation'          
         ,cr.ResumeID as 'ResumeID'          
           ,isnull((select isnull((select sd.SkillDetailID          
                 ,sd.SkillsID          
                 ,sd.SkillID          
                 ,sd.SkillLevelID          
                 ,sd.LastUsed          
                 ,sd.YearsUsed          
                  ,slm.SkillLevelName          
                 ,sm.SkillName             
                 ,rs.ResumeID                     
                 from SkillDetail sd with (nolock)          
         INNER JOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SD.SkillDetailID=SDPL.SkillDetailID          
                 LEFT JOIN  SkillLevelMaster slm with (nolock) ON slm.SkillLevelID=sd.SkillLevelID           
                 LEFT JOIN  SkillMaster sm with (nolock) ON sm.SkillID=sd.SkillID               
                 where sd.SkillsID=rs.SkillsID           
                ORDER BY SDPL.PriorityLevel DESC          
                  for xml PATH('SkillDetailMetadataVm'), type          
              ) ,'')          
from ResumeSkills rs with (nolock)          
            where rs.ResumeID=cr.ResumeID           
              for xml PATH(''), type          
            ),'')  as 'ResumeSkills'          
         from CandidateResume cr with (nolock)          
         where cr.CandidateID=cand.CandidateID           
               for xml PATH(''), type          
      ),'')          
                
                
      ,isnull((select top 1 cs.IsNegotiable          
             ,cs.MaxSalary          
             ,cs.MinSalary          
             ,cs.PayRateTypeID          
             ,cs.SalaryID          
        from CandidateSalary cs with (nolock)          
         where cs.CandidateID=cand.CandidateID           
       for xml PATH(''), type            
      ) ,'') as 'CandidateSalary'          
                
     for xml PATH(''), type)          
    as 'CandidateDetail'          
    ,(Select           
              
     isnull((select cpe.CandidatePastEmploymentID          
         ,cpe.EmployerName          
         ,cpe.StartDate          
         ,cpe.EndDate          
         ,cpe.Comments          
         ,cpe.Location          
         ,cpe.CandidateID          
         ,cpe.JobTitle          
       from CandidatePastEmployment cpe with (nolock)          
        where cpe.CandidateID=cand.CandidateID          
        AND IsActive = 1          
      for xml PATH('CandidatePastEmploymentMetadataVm'), type            
     ) ,'') as 'CandidatePastEmployments'          
               
     for xml PATH(''), type          
    )as 'AdditionalInfo'           
              
     from CandidateMaster cand with (nolock)            
     LEFT JOIN CandidateNotes CN ON CN.CandidateID = cand.CandidateID          
     LEFT JOIN CandidateReferral CR ON CR.CandidateID = cand.CandidateID          
     LEFT JOIN vw_HiredCandidateList hired ON hired.CandidateID = cand.CandidateID          
     LEFT JOIN  CandidateVisa CV with (nolock) ON CV.CandidateID=cand.CandidateID          
     LEFT JOIN VisaMaster VM with (nolock) ON VM.VisaID = CV.VisaID          
    LEFT JOIN (SELECT TOP 1 UserFavouriteTxnID,CandidateID FROM  UserFavouriteTxn  WITH(NOLOCK) WHERE UserID=@UserID) AS UT  ON UT.CandidateID=cand.CandidateID           
     LEFT JOIN CandidateJobSearchPriority CJSP WITH (NOLOCK) ON CJSP.CandidateID = cand.CandidateID          
   LEFT JOIN JobSearchPriorityMaster JSPM WITH (NOLOCK) ON JSPM.JobSearchPriorityID = CJSP.JobSearchPriorityID          
   LEFT JOIN CandidateAvailability CAVAL WITH (NOLOCK) ON CAVAL.CandidateID = cand.CandidateID          
     LEFT JOIN (Select S.CandidateID,S.RequirementID,S.SelectionID FROM Selection S WITH(NOLOCK) INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID=SS.SelectionID WHERE SS.ActionID>=3) AS Sel  ON  Sel.CandidateID=cand.CandidateID AND           
     Sel.RequirementID = @RequirementID          
     LEFT JOIN ClientHiringManagerContactTxn CHMAD WITH(NOLOCK)          
       ON CHMAD.ClientHiringManagerID=  (SELECT TOP 1 ClientHiringManagerID from ClientUserTxn where UserID = @UserID)          
      LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)          
       ON AD.AddressID=CHMAD.AddressID          
  where cand.CandidateID=@ID          
  for xml PATH(''), type          
  )            
  for xml path('CandidateInformationVm')           
 ) as xmlString           
           
 --Candidate Resume           
 select top 1 dcr.DisplayCandidateResumeID            
       ,dcr.HTMLResumeContent as HTMLResumeContent          
     from DisplayCandidateResume dcr with (nolock)          
    where dcr.CandidateID=@ID          
          
 --Interview Details          
  SELECT ID.InterviewDetailID,ID.InterviewID,ID.InterviewDateTime,ID.InterviewStartTime,ID.InterviewEndTime,ID.InterviewResultID,ID.InterviewMeetingPurposeID          
   FROM InterviewDetail ID             
   INNER JOIN (          
    SELECT IT.InterviewID FROM SELECTION S          
    INNER JOIN (Select SelectionID,MultipleSelectionID FROM MultipleSelection  WHERE ActionTaken=5) MS on S.SelectionID=MS.SelectionID          
    INNER JOIN InterviewTxn IT on IT.MultipleSelectionID=MS.MultipleSelectionID          
    WHERE S.RequirementID=@RequirementID and S.CandidateID=@ID          
   ) IMS ON ID.InterviewID= IMS.InterviewID          
   WHERE ID.InterviewResultID=7 AND ID.InterviewStartTime<>'' and ID.InterviewEndTime<>'' and ID.InterviewMeetingPurposeID<>''          
          
 --SELECT IM.InterviewID,IM.InterviewDateTime,IM.InterviewStartTime,IM.InterviewEndTime,ID.InterviewDetailID,IM.InterviewResultID FROM InterviewMaster IM          
 --  INNER JOIN InterviewDetail ID ON IM.InterviewID = ID.InterviewID          
 --  INNER JOIN (          
 --   SELECT IT.InterviewID FROM SELECTION S          
 --   INNER JOIN (Select SelectionID,MultipleSelectionID FROM MultipleSelection  WHERE ActionTaken=5) MS on S.SelectionID=MS.SelectionID          
 --   INNER JOIN InterviewTxn IT on IT.MultipleSelectionID=MS.MultipleSelectionID          
 --   WHERE S.RequirementID=@RequirementID and S.CandidateID=@ID          
 --  ) IMS ON IM.InterviewID= IMS.InterviewID          
             
 --  --Interview Slots          
 --  SELECT ITS.InterviewTimeSlotTxnID,ITS.InterviewID,ITS.InterviewDateTime,ITS.InterviewStartTime FROM InterviewTimeSlotTxn ITS             
 --  INNER JOIN           
 --  (          
 --   SELECT IT.InterviewID FROM SELECTION S          
 --   INNER JOIN (Select SelectionID,MultipleSelectionID FROM MultipleSelection  WHERE ActionTaken=5) MS on S.SelectionID=MS.SelectionID          
 --   INNER JOIN InterviewTxn IT on IT.MultipleSelectionID=MS.MultipleSelectionID          
 --   WHERE S.RequirementID=@RequirementID and S.CandidateID=@ID          
 --  ) IMS ON ITS.InterviewID= IMS.InterviewID          
 --  WHERE ITS.IsActive=1           
 --  --AND ITS.UserTypeID=4 --Employer                           
          
   --Requirement          
 --SELECT           
   --   (SELECT RequirementCode_Display FROM UDF_SC_GetRangamJobReqNo(RM.ClientID,@RequirementID)) AS RequirementCode,          
   --RM.RequirementJobDescription,          
   -- jtm.JobTitleText,          
   -- coalesce(ctm.CityName+', ', '')+COALESCE(stm.StateShortName+' ', '') AS Location,CC.ClientName CompanyName,ctm.CityName,stm.StateName,          
   -- CreatedDate = CASE          
   --                       WHEN Rdate.CreatedDate IS NULL          
   --                       THEN ''          
   --                 ELSE CONVERT(VARCHAR(12), Rdate.CreatedDate, 101)          
   --                   END              
   --FROM RequirementMaster RM WITH (NOLOCK)          
   -- INNER JOIN ClientMaster CC with (NoLock)  ON CC.ClientID = RM.ClientID          
   --    INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID                 
   --    LEFT JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID          
   --    LEFT JOIN AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID          
   --    LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = am.ZIPCodeID          
   --    LEFT JOIN CityMaster ctm WITH (NOLOCK) ON ctm.CityID = zm.CityID          
   --    LEFT JOIN StateMaster stm WITH (NOLOCK) ON stm.StateID = ctm.StateID          
   --    LEFT JOIN CountryMaster cttm WITH (NOLOCK) ON stm.CountryID = cttm.CountryID          
   --    LEFT JOIN RequirementStatusTxn rstxn WITH (NOLOCK) ON rstxn.RequirementID = rm.RequirementID          
   --  LEFT JOIN RequirementDates Rdate WITH (NOLOCK) ON Rdate.RequirementID = rm.RequirementID               
   --WHERE rm.RequirementID = @RequirementID          
          
          
          
 --Submitted Resume          
  SELECT TOP 1 sr.ResumeID,          
                    sr.FileName,          
                    sr.CreatedDate,          
     sr.CandidateID,          
     sr.FileExtension,          
     (SELECT count(*)  from Selection WITH (NOLOCK)  WHERE CandidateID= @ID) AS CandidateNOA          
            FROM SubmissionResume sr WITH (nolock)          
            WHERE sr.CandidateID = @ID          
   ORDER BY sr.CreatedDate desc;          
 SELECT TOP 1 RequestStatus          
   FROM CandidateReferenceRequest CRR WITH (NOLOCK)          
   WHERE CRR.CandidateID = @ID AND CRR.RequestedBy = @UserID           
   ORDER BY CRR.CandidateReferenceRequestID  DESC          
                   
  END TRY          
  BEGIN CATCH          
    EXEC uspErrorHandling          
  END CATCH;          
END

GO


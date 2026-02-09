CREATE PROCEDURE [dbo].[Beta_usp_Get_Candidate_AdditionalTab]                               
--===============================================                              
 --Author  : Haresh Kyada                              
 --Created ON. : 21/11/2017                              
 --Description : Candidate Additional Info for individual candidate                              
 --Parameter : exec [Beta_usp_Get_Candidate_AdditionalTab] 1,2828314                              
                                 
--===============================================                              
/*                                    
Change History ----------------------------------------------------------------------------                                    
SrNo.    Changed by   Changed Date                           Desc.                                    
1  Srishti Gaur  1-July-2024   Add a column IsMergeCandidate to check if duplicates are available - 10404                  
2  Brijesh Dixit  17-Jan-2025         CAB 11220                
3  Brijesh Dixit  3-Jan-2025   CAB 11220 - enhancement                
4  Hrishikesh Nangare 13-May-2025   Added CandiateSupportContactID in the select statement            
5  Vishakha Thorave   7/7/2025         Added the Column's to add the toolip for talentshowcase. 
6  Aravindhan. R	   28-Nov-2025         SkillLevelIDV select statement skillSubTypeID swapped in synch with hiiden value and IU proc 
                
*/                             
 @CompanyID TINYINT=0                              
 ,@CandidateID INT = 0                              
AS                              
                              
BEGIN                              
 BEGIN TRY                              
 SET NOCOUNT ON              
             
   DECLARE @TalentshowCaseReason VARCHAR(MAX),             
        @ResonTypeID INT,             
        @UserNameofRecruiter VARCHAR(100);            
            
  SELECT TOP 1             
   @UserNameofRecruiter = u.DisplayUserName,              
   @TalentshowCaseReason = (              
    SELECT STRING_AGG(rm.Reason, ', ')                
    FROM STRING_SPLIT(Tsc.TalentShowCaseReasonIDS, ',') AS split                
    INNER JOIN TalentShowCaseReasonMaster rm                 
    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID                
   ),              
   @ResonTypeID = (              
    SELECT TOP 1 rt.ReasonTypeID                 
    FROM STRING_SPLIT(Tsc.TalentShowCaseReasonIDS, ',') AS split                
    INNER JOIN TalentShowCaseReasonMaster rm                 
    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID                
    INNER JOIN ReasonTypeMaster rt                
    ON rm.ReasonTypeID = rt.ReasonTypeID                
   )              
  FROM                 
   CandidateTalentShowCaseHistory Tsc                 
  INNER JOIN                 
   UserMaster U ON U.Userid = Tsc.CreatedBy                
  WHERE                 
   Tsc.CandidateID = @CandidateID               
  ORDER BY             
   Tsc.CreatedDate DESC;              
                
  SELECT               
   CM.CandidateID                              
   ,CM.FirstName                              
   ,cm.LastName                              
   ,cm.Email                              
   ,cm.Mobile                              
   ,cm.Home                              
   ,cm.Work                              
   ,cm.WorkExt                              
   ,cm.CityName                              
   ,cm.StateName                              
   ,cm.StateShortName                              
   ,cm.MainAddress                              
   ,cm.ZIPCode                               
   ,cm.Relocation                              
   ,cm.TotalYears                              
   ,cm.MinSalary                              
   ,cm.MaxSalary                              
   ,cm.PayRateTypeText                              
   ,cm.VisaName                              
   ,cm.CreatedDate                              
   ,cm.PortalNameText                              
   ,cm.ProfileUpdated                         
   ,CM.EmployeeSID                         
   ,CIT.IsIntakeCompleted                         
   ,CIT.IntakerName     
   ,IntakeDate=FORMAT(CIT.IntakeDate, 'MM/dd/yyyy')                
   ,CSC.CandiateSupportContactID              
   ,CSC.SupportPersonName                            
   ,CSC.SupportPersonEmail                           
   ,CSC.SupportPersonPhone                         
   ,CSC.IncludeInMeetings                         
   ,POCT.PrimaryPOCUserID             
   ,@TalentshowCaseReason TalentshowCaseReason             
   ,@ResonTypeID ReasonTypeID       
   ,@UserNameofRecruiter UserNameofRecruiter            
   ,AT.IsAccomodationRequired,                        
   AT.CandidateNotes as AccomodationNote,                      
   SkillLevelIDV =(select top 1 SkillLevelID from [CandidateRating] where SkillSubTypeID = 1 and SkillTypeID = 1 and CandidateID = @candidateId),                      
   SkillLevelIDW =(select top 1 SkillLevelID from [CandidateRating] where SkillSubTypeID = 2 and SkillTypeID = 1 and CandidateID = @candidateId),                
   CategoryTypesNote =               
   (select Top 1 CandidateNotes from CandidateTypeTxn WHERE CandidateID = @candidateId),              
   CategorySubTypesNote = (select Top 1 CandidateNotes from CandidateSubTypeTxn WHERE CandidateID = @candidateId),              
   CategoryTypeIds =               
   (SELECT STUFF((SELECT ',' + CAST(CT.CandidateTypeid AS VARCHAR(10))               
   FROM CandidateTypeTxn CT               
   LEFT JOIN candidateMaster C               
   ON CT.CandidateID = C.CandidateID               
   WHERE C.CandidateID = CM.CandidateID FOR XML PATH('')), 1, 1, '')),               
              
   CategorySubTypeIds =(SELECT STUFF((SELECT ',' + CAST(CT.CandidateSubTypeMasterID AS VARCHAR(10)) FROM CandidateSubTypeTxn                         
   CT LEFT JOIN candidateMaster C ON CT.CandidateID = C.CandidateID WHERE C.CandidateID = CM.CandidateID FOR XML PATH('')), 1, 1, ''))                           
   ,CandidateFlags=STUFF((SELECT ', ' + STR(CF.FlagID) FROM CandidateFlag CF  WITH (NOLOCK)                              
   WHERE CF.CandidateID = CM.CandidateID                              
   FOR XML PATH ('')),1,2,'')                              
   ,Comment=(SELECT TOP 1 Comment FROM CandidateFlag CF  WITH (NOLOCK)                              
   WHERE CF.CandidateID = CM.CandidateID AND (Comment IS NOT NULL OR Comment<>''))                              
                       
   ,ca.AvailabilityID                              
   ,ca.AvailableWithIn                              
   ,AvailablityDate=FORMAT(ca.AvailablityDate, 'MM/dd/yyyy')                                
   ,AvailableComment=ca.Comment                              
                      
   ,cr.CandidateReferredByID                              
   ,cr.ClientID                              
   ,cr.IsRCIEmployee                              
   ,cr.ReferredEmail                              
   ,cr.ReferredName                              
   ,cr.ReferredPhone                              
   ,cr.ReferredRelationship                                
                                
   ,RefSend.TotalTimesEmailSent                              
   ,RefSend.RefMailSentBy                              
   ,RefSend.RefMailSentDate                              
   ,RelocationCity=(SELECT STUFF((SELECT ','+cities.CityName+ISNULL('('+csm.StateShortName+')','')                               
   FROM CandidateRelocation crec WITH (NOLOCK)                              
   LEFT OUTER JOIN CityMaster cities WITH (NOLOCK)                               
   ON cities.CityID=crec.CityID                              
   LEFT OUTER JOIN StateMaster csm WITH (NOLOCK)                               
   ON csm.StateID=cities.StateID                              
   WHERE crec.CandidateID=cm.CandidateID                              
   FOR XML PATH('')),1,1,''))                              
   ,RelocationState=(SELECT STUFF((SELECT ','+csm.StateName                              
   FROM CandidateRelocation crec WITH (NOLOCK)                              
   INNER JOIN StateMaster csm WITH (NOLOCK)                               
   ON csm.StateID=crec.StateID                  
   WHERE crec.CandidateID=cm.CandidateID AND crec.CityID IS  NULL                              
   FOR XML PATH('')),1,1,''))                              
   ,Flags.Hotlisted                              
   ,DNC,UnSubscribed                              
   ,UnSubscribedSMS,                            
   IsHired=CASE WHEN hired.CandidateID>0 THEN 1 ELSE 0 END                              
   ,CandidateFlagStatus=CF.candidateID                              
   ,CPS.ResumeSummary as ResumeSummary                              
   ,CPS.ExecutiveSummary as ExecutiveSummary          
   ,CPS.ManagementSummary as ManagementSummary                              
   ,CPS.CandidateProfessionalSummaryDetailsID                              
   ,CM.CountryShortName                              
   ,CM.CandidateJobLocationID                              
   ,CM.CountryID                              
   ,CT.TravelID                  
   ,CM.VerifiedByEmail     
    ,CASE     
        WHEN EXISTS (SELECT 1 FROM Candidateflag f WHERE f.flagid = 27 AND f.CandidateID = CM.CandidateID)     
        THEN 1    
        ELSE 0    
    END AS IsTalentShowcase    
   ,IsMergeCandidate =                               
   (CASE WHEN EXISTS (SELECT 1 FROM CandidateMergeTxn CMT WITH(NOLOCK) WHERE CM.CandidateID =  CMT.CandidateID or CM.CandidateID = CMT.MergedCandidateID)                              
   THEN 0 ELSE                               
   CASE WHEN EXISTS (Select 1 from [CandidateDuplicateProfile] CDP WITH(NOLOCK) WHERE CDP.CandidateID =  CM.CandidateID                              
   ) THEN 1 ELSE 0 END                              
   END)       
      ,IsEmail = ISNULL(CPC.IsEmail, 0)      
   ,IsSms   = ISNULL(CPC.IsSMS, 0)      
   ,IsPhone = ISNULL(CPC.IsPhone, 0)      
   ,IsOther = ISNULL(CPC.IsOther, 0)      
  FROM Beta_vw_Candidate_All_Detail CM                
  LEFT JOIN Beta_vw_Candidate_Flags Flags                              
  ON Flags.CandidateID=CM.CandidateID                              
  LEFT JOIN Beta_vw_HiredCandidateList hired                              
  ON hired.CandidateID=CM.CandidateID                              
  LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)                              
   ON CF.CandidateID = CM.CandidateID                              
  LEFT JOIN CandidateAvailability CA WITH (NOLOCK)                              
  ON CA.CandidateID=CM.CandidateID      
  LEFT JOIN CandidatePreferredCommunication CPC WITH (NOLOCK)      
    ON CM.CandidateID = CPC.CandidateID      
  LEFT JOIN CandidateReferral CR WITH (NOLOCK)                              
  ON CR.CandidateID=CM.CandidateID                             
  LEFT JOIN CandidateAccomodationTxn AT WITH (NOLOCK)                          
  ON CM.candidateID = AT.candidateid                         
  LEFT JOIN CandidatePrimaryPOCTxn POCT  WITH (NOLOCK)                          
  ON CM.candidateID = POCT.candidateid                        
  LEFT JOIN CandidateSupportContact CSC  WITH (NOLOCK)                          
  ON CM.candidateID = CSC.candidateid                        
  LEFT JOIN CandidateIntakeTxn CIT  WITH (NOLOCK)                          
  ON CM.candidateID = CIT.candidateid                        
  LEFT JOIN (SELECT TOP 1                               
  TotalTimesEmailSent=COUNT(CandidateID) OVER()                                
  ,RefMailSentDate                               
  ,RefMailSentBy=ISNULL(UM.DisplayUserName,SUBSTRING(UM.UserEmail,0,CHARINDEX('@',UM.UserEmail,0)))                               
  ,cre.CandidateID                              
  FROM CandidateReferenceEmail CRE                               
  INNER JOIN UserMaster UM                               
   ON CRE.RefMailSentByUser = UM.UserID                              
  WHERE CandidateID = @CandidateID AND cre.CompanyID=@CompanyID                              
  ORDER BY RefMailSentDate DESC                              
  ) RefSend ON RefSend.CandidateID=CM.CandidateID                              
                                  
  LEFT JOIN CandidateProfessionalSummaryDetails CPS ON CM.CandidateID=CPS.CandidateID                              
  LEFT JOIN CandidateTravel CT ON CM.CandidateID = CT.CandidateID                
                
  WHERE CM.CandidateID=@CandidateID and CM.CompanyID=@CompanyID                              
                               
  EXEC Beta_usp_GetAll_Candidate_Rating @CompanyID,@CandidateID                              
                              
  EXEC Beta_usp_Get_CandidateOtherTab @CandidateID,@CompanyID                              
                               
  END TRY                              
  BEGIN CATCH                              
    EXEC uspErrorHandling                              
  END CATCH;                              
END

GO


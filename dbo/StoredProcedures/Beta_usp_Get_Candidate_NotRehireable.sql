      
CREATE PROCEDURE [dbo].[Beta_usp_Get_Candidate_NotRehireable]                 
/*                
 Author  : Haresh Kyada                
 Updated ON. : 26/12/2017                
 Description : Get Candidate Not Rehireable Details                
 Parameter : Exec [dbo].[usp_Get_Candidate_NotRehireable]                
     @CandidateID = 285989,                
     @ClientIDs = N'1,31,180',                 
     @Comment = N'Not rehireable at Horizon BCBS.',                     
 exec  [dbo].[usp_Candidate_NotRehireable]                
     @CandidateID =799185,@Flag =2                
                
*/               
/*                      
Change History ----------------------------------------------------------------------------                      
SrNo.    Changed by        Changed Date               Desc.                      
1        Srishti Gaur       1-July-2024         Add a column IsMergeCandidate to check if duplicates are available - 10404                      
2        Brijesh Dixit      17-Jan-2025         CAB 11220              
3        Brijesh Dixit      3-Jan-2025          CAB 11220 - enhancement           
4        Vishakha Thorave   7-July-2025         Added the Column's to add the toolip for talentshowcase          
              
*/               
@CandidateID INT = 0                
,@CompanyID TINYINT=0                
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
          
  Select CM.CandidateID                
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
  ,cnr.Comment                
  ,cm.ProfileUpdated          
  ,@TalentshowCaseReason TalentshowCaseReason           
  ,@ResonTypeID ReasonTypeID          
  ,@UserNameofRecruiter UserNameofRecruiter          
  ,STUFF((SELECT ', ' + CAST(ClientID AS VARCHAR(10)) [text()]                
   FROM CandidateNotRehireableTxn cnrtxn                
   WHERE CandidateNotRehireableID = CNR.CandidateNotRehireableID                
   FOR XML PATH(''), TYPE)                
   .value('.','NVARCHAR(MAX)'),1,2,' ') as 'ClientIDs'                
  ,Flags.Hotlisted                
  ,DNC,UnSubscribed         
  ,UnSubscribedSMS                
  ,IsHired=CASE WHEN hired.CandidateID>0 THEN 1 ELSE 0 END                
  ,CandidateFlagStatus=CF.candidateID                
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
  FROM Beta_vw_Candidate_All_Detail CM WITH(NOLOCK)                
   LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)                
      ON CF.CandidateID = CM.CandidateID                
   LEFT JOIN Beta_vw_Candidate_Flags Flags                
    ON Flags.CandidateID=CM.CandidateID    
 LEFT JOIN CandidatePreferredCommunication CPC WITH (NOLOCK)    
    ON CM.CandidateID = CPC.CandidateID    
   LEFT JOIN Beta_vw_HiredCandidateList hired                
    ON hired.CandidateID=CM.CandidateID                 
   LEFT JOIN CandidateNotRehireable CNR WITH (NOLOCK)                 
    ON CNR.CandidateID=CM.CandidateID                
  WHERE CM.CandidateID=@CandidateID and CM.CompanyID=@CompanyID                
                 
  END TRY                
  BEGIN CATCH                
    EXEC uspErrorHandling                
  END CATCH;                
END

GO


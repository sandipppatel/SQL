CREATE   PROCEDURE [dbo].[Beta_usp_Get_DisplayCandidateResume]                                     
/*                                    
Author  : Nikita                                    
Created ON. : 08/10/2015                                    
Description : Display Resume for individual candidate                                    
Parameter : exec [Beta_usp_Get_DisplayCandidateResume]  1227790 , 0                                    
----------------------------------------------------------------------------------------------------                                    
Update History :-                                    
----------------------------------------------------------------------------------------------------                                    
SrNo.   UpdatedDate      UpdatedBy                   Description                                    
1.    01 Apr 2024      Ravisha      remove condition for 24 hour CAB 10365                            
2     11 June 2025     Vishakha     added select query to get the job fit analysis report                      
3     18 June 2025     Vishakha     removed select query to get the job fit analysis report        
4     08 August 2025   Abhishek  Added Candidates Recently Viewed Jobs list   CAB 12008  
----------------------------------------------------------------------------------------------------*/                                    
 @CandidateID INT = 0                      
AS                                    
                                    
BEGIN                                    
  BEGIN TRY                                    
    SET NOCOUNT ON                                    
 select  dcr.DisplayCandidateResumeID                                    
   ,dcr.CandidateID                                    
   --,dcr.HTMLResumeContent                                         
   ,HTMLResumeContent=CASE WHEN CF.candidateID>0 THEN                                   
   'This candidate is either NOT HIRE ABLE or HAS UNSUBSCRIBE in SOURCEPROS. Also, DO NOT CALL flag might be enable. This is the reason CANDIDATE RESUME is NOT DISPLAYED...'                                   
   ELSE dcr.HTMLResumeContent END                                    
                                                
 from DisplayCandidateResume dcr with (nolock)                                    
  LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)                                    
   ON CF.CandidateID = dcr.CandidateID                                    
 where dcr.CandidateID=@CandidateID                                     
                                     
                                     
  select top 3 ccTxn.CandidateCallConversationTxnID                                    
   ,tm.TemplateTitle                                    
   ,cc.CallSummary                                    
   ,FORMAT(ccTxn.CandidateCallConversationDate , 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate                                    
   ,rm.RequirementID                                    
   ,rm.RequirementCode                                    
   ,um.DisplayUserName as CallLogby                                    
   ,um.UserID as CallLogByID               
    ,'TA Recruiter Logs' AS SourceLog                 
    ,COUNT(1) over() as TotalCount                                    
    from CallConversation cc with(nolock)                                    
    left join TemplateMaster tm with(nolock)                                    
    on tm.TemplateID=cc.TemplateID                                    
   inner join CandidateCallConversationTxn ccTxn with(nolock)                                    
    on ccTxn.CallConversationID=cc.CallConversationID                                    
   inner join RequirementMaster rm with(nolock)                                    
    on rm.RequirementID=ccTxn.RequirementID                                    
   inner join UserMaster um with(nolock)      
    on um.UserID=ccTxn.UserID                                    
   where ccTxn.CandidateID=@CandidateID                               
   and  tm.TemplateID not in(12,19)                                    
   --and CandidateCallConversationDate>=dateadd(hour,-24,GETDATE()) //Commented for CAB 10365                                    
   Order by ccTxn.CandidateCallConversationDate desc                                    
                                    
                                    
   select fm.FlagName,cf.Comment from CandidateFlag cf with(nolock)inner join                                      
   FlagMaster fm with(nolock) on fm.FlagID=cf.FlagID                                    
   where cf.CandidateID=@CandidateID                                    
                                    
    DECLARE @CandidateInformationMetaDataID INT =                                    
   (Select CandidateInformationMetaDataID FROM AIDataLake.dbo.CandidateInformationMetaData WITH (NOLOCK) WHERE CandidateID=@CandidateID                                     
                                        AND SourceID = 1)                                 
                                    
                      SELECT CandidateInformationMetaDataID                                    
                             ,CandidateID                                    
                             ,FirstName + ' '+ LastName as CandidateName                                    
                             ,Email                                    
                             ,PhoneNumber                                    
                             ,Location                                    
                             ,NULLIF(Zipcode, '')Zipcode                                    
                             ,OverallExperience                                    
                             ,NULLIF(CandidateProfileLinks, '')CandidateProfileLinks                                    
                             ,Summary                                   
                             ,CreatedDate                                    
                      FROM AIDataLake.dbo.CandidateInformationMetaData  WITH (NOLOCK)                                   
                      WHERE CandidateID=@CandidateID                                     
                        AND SourceID = 1                                     
                                    
    Select CandidateExperienceMetaDataID                                    
                 ,JobTitle                                    
                 ,CompanyName                                    
                 ,Industry                                    
                 ,EmploymentStartDate                                    
                 ,EmploymentEndDate                                    
                 ,YearsOfExperience                                    
                 ,EmploymentLocation                                    
                 ,UsedSkills                                    
                 ,RolesAndResponsibilities                                    
       FROM AIDataLake.dbo.CandidateExperienceMetaData WITH (NOLOCK)                                    
    WHERE CandidateInformationMetaDataID  =@CandidateInformationMetaDataID                             
;                      
WITH RecentlyViewedJobs AS   
(  
    SELECT top 10   
        cra.CandidateRequirementActivityTxnID,  
        ISNULL(cra.RequirementID, cra.JobCollectionID) AS MainID,  
        rm.RequirementID,  
        rm.RequirementCode,  
        rm.ClientID,  
       ISNULL(jtm.JobTitleText, jc.JobTitle) AS JobTitle,  
       Location, 
        jc.JobCollectionID,  
       cra.JobActivityDate AS CreatedDate,  
       ROW_NUMBER() OVER   
        (  
            PARTITION BY ISNULL(cra.RequirementID, cra.JobCollectionID)  
            ORDER BY cra.JobActivityDate DESC  
        ) AS rn  
    FROM CandidateRequirementActivityTxn cra WITH (NOLOCK)  
  LEFT JOIN RequirementMaster rm WITH (NOLOCK)  
        ON rm.RequirementID = cra.RequirementID  
    LEFT JOIN JobCollection jc WITH (NOLOCK)  
        ON jc.JobCollectionID = cra.JobCollectionID  
    LEFT JOIN JobTitleMaster jtm WITH (NOLOCK)  
        ON jtm.JobTitleID = rm.JobTitleID  
    WHERE cra.CandidateID = @CandidateID  
      AND cra.JobActivityTypeID = 4  
)  
SELECT                   
    RequirementID,                  
    RequirementCode,                  
    ClientID,                  
    JobTitle,   
    Location,
    JobCollectionID,  
   CreatedDate           
FROM RecentlyViewedJobs                  
WHERE rn = 1                  
ORDER BY CreatedDate DESC;                  
                   
                                              
  END TRY                                    
  BEGIN CATCH                                    
    EXEC uspErrorHandling            
  END CATCH;                                    
END

GO


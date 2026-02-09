  
            
CREATE   PROCEDURE[dbo].[Beta_usp_CandidateMatches_Submission]                
/*                
Author  : Haresh Kyada                
Created On : 11/14/2018                
Parameters : EXEC  [dbo].[Beta_usp_CandidateMatches_Submission]                
    @PageNo = 1,                
    @PageSize = 50,                
    @ActionID=3,                
 ,@FilterBy = 0              
    @PendingAction=4                
    ,@RequirementID=46103                
    ,@Search =null                 
    ,@CompanyID=1                
*/                
                
--SrNo. UpdatedDate           UpdatedBy            Description                
--1. 22-FEB-2024        Shailesh Desai    CAB ID 10229 Added CallConfirmed in Select                
--2. 25-march-2025      chaitali shinde   left join of CurrencyMaster            
--3    | Haresh Kyada| 21-AUG-2025  | RangamWorks Group policy apply for role        ---      
  --4.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons    
  --5.  Abhishek Thakur  24-sept-2025     Added Source text property  
  --6. 01-OCT-2025 Haresh Kyada remove linkid null condition not required (previous chnages updated --4)  
@PageNo INT = 1                
,@PageSize INT = 10                
,@ActionID INT =3                
,@FilterBy BIT = 0              
,@PendingAction INT =4                
,@RequirementID INT =NULL                
,@Search VARCHAR(2000)=NULL                
,@CompanyID TINYINT =NULL      
,@UserID INT=NULL      
AS                
BEGIN                
 BEGIN TRY                
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED                
  SET NOCOUNT ON                
  DECLARE @PermissionID INT;        
   SELECT @PermissionID = PermissionID        
 FROM UserPermission WITH (NOLOCK)        
 WHERE UserID = @UserID        
   AND PermissionID = (        
   SELECT KeyValue        
   FROM AppConfig WITH (NOLOCK)        
   WHERE KeyText = 'RangamWorks-Groups'        
   );        
   SET @PermissionID = ISNULL(@PermissionID, 0);    
  IF (@Search='' OR @Search IS NULL)                
   BEGIN                 
    SET @Search='""'                
   END                
                   
  IF @PageSize IS NULL                
   SET @PageSize = 10                
                
  DECLARE @firstRecord INT                
                
  SET @firstRecord = (@pageNo - 1) * @pageSize                
                
;with CTE as(              
  SELECT ISNULL(ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL), cm.CompanyID) AS CandidateName                
   ,CM.Home             
   ,ISNULL(Cur.CurrencySymbol,'$') AS CurrencySymbol            
   ,CM.Mobile                
   ,CM.Fax                
   ,CM.Work                
   ,CM.WorkExt                
   ,CandidateFlagStatus=CCF.candidateID                
   ,cf.UnSubscribedSMS                 
   ,IsHired=CASE WHEN Hired.CandidateID>0 THEN 1 else 0 end                 
   ,Veterans=(select max(PortalID) from CandidatePortal WITH (NOLOCK) where PortalNameID=12 And CandidateID=CM.CandidateID)                
   ,CSM.SourceText              
   ,S.RequirementID                
   ,cm.CandidateID        
   ,S.SelectionID                
   ,ms.ActionTakenDate                
   ,prsM.ProspectiveID                
   ,RM.ClientID                
   ,SubmissionID=CASE WHEN Sm.SubmissionID IS NULL THEN                 
     prsM.ProspectiveID                 
    ELSE                
     SM.SubmissionID                 
    END                 
                
  ,SubmissionStatusText=CASE WHEN Sm.SubmissionID IS NULL THEN                 
     CASE WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3 THEN 'Reject'                
     WHEN INS.ResumeStatus=1 THEN 'Accept'                
     WHEN INS.ResumeStatus=2 THEN 'On hold'                
     WHEN INS.ResumeStatus=4 THEN 'Pending Action'                
     WHEN INS.ResumeStatus=5 THEN 'Under Review'                
     WHEN INS.ResumeStatus=6 THEN 'Ready for Submission'                
     ELSE                
      'Pending Action'                
     END                
    ELSE                
    CASE WHEN SM.SubmissionStatus =2 THEN 'Submitted'                      
     WHEN INS.ResumeStatus=6 THEN 'Ready for Submission'                
     WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3  THEN 'Reject'                
     WHEN INS.ResumeStatus=1 THEN 'Accept'                
     WHEN INS.ResumeStatus=2 THEN 'On hold'                
     WHEN INS.ResumeStatus=4 THEN 'Pending Action'                
     WHEN INS.ResumeStatus=5 THEN 'Under Review'                     
     WHEN SM.SubmissionStatus=1 AND sm.IsRTS=1 THEN                 
      'Pending Action'                
     ELSE           
      'Pending Action'                 
     END                
    END                
   ,SubmissionStatus=CASE WHEN Sm.SubmissionID IS NULL THEN                 
     CASE WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3 THEN 3 --'Reject'                
     WHEN INS.ResumeStatus=1 THEN 1 --Accept                
     WHEN INS.ResumeStatus=2 THEN 2 --'On hold'                
     WHEN INS.ResumeStatus=4 THEN 4 --'Pending Review'                     
     WHEN INS.ResumeStatus=5 THEN 5 --'Under Review'                
     WHEN INS.ResumeStatus=6 THEN 6 --'Ready for Submission'                
     ELSE           
      4                 
     END                
    ELSE                
    CASE WHEN SM.SubmissionStatus =2 THEN 7 --'Submitted'                     
     WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3 THEN 3 --'Reject'                
     WHEN INS.ResumeStatus=1 THEN 1 --Accept                
     WHEN INS.ResumeStatus=2 THEN 2 --'On hold'                
     WHEN INS.ResumeStatus=4 THEN 4 --'Pending Review'                     
     WHEN INS.ResumeStatus=5 THEN 5 --'Under Review'                
     WHEN INS.ResumeStatus=6 THEN 6 --'Ready for Submission'                
                     
     WHEN SM.SubmissionStatus=1 AND sm.IsRTS=1 THEN                 
      4                
     ELSE                      
      4                 
     END                
    END                
   ,PayRateToCandidate=CASE WHEN Sm.SubmissionID IS NULL THEN                 
     nullif(convert(varchar,prsM.Amount) + '/'+ prsPT.PayRateTypeText,'')                
    ELSE                
     COALESCE(convert(varchar,sm.PayRateToCandidate) + ' / ','')+ PT.PayRateTypeText                 
    END                
   ,BillRateFromClient= CASE WHEN Sm.SubmissionID IS NULL THEN                 
     COALESCE(convert(varchar,RRATE.BillRateFromClient) + ' / ','')+ RPT.PayRateTypeText                
    ELSE                 
     COALESCE(convert(varchar,sm.BillRateFromClient) + ' / ','')+ PT.PayRateTypeText                  
    END                
   ,SubmissionComment=CASE WHEN SM.SubmissionID IS NULL THEN                 
     prsM.Comments                
    ELSE SMC.SubmissionComment END                
                     
   ,SubmittedBy=UM.DisplayUserName                 
   ,sm.IsRTS                
   ,IsPipelineReq=CASE WHEN EXISTS(SELECT 1 FROM RequirementPipelineTxn  WITH(NOLOCK)                
     WHERE PipeLinedRequirementID=@RequirementID)                
     THEN 1 ELSE 0 END                 
   ,CallConfirmed=(SELECT MAX(CC.TemplateID) FROM CandidateCallConversationTxn cct WITH (NOLOCK)                 
      LEFT JOIN CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID                    
     WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID                       
      )               
   ,              
  PreviousSubmittedConfirmed=  (SELECT MAX(ms.MultipleSelectionID) from MultipleSelection MS WITH (NOLOCK)                 
        inner join Selection Sinner WITH (NOLOCK) ON Sinner.SelectionID=Ms.SelectionID                
        inner join SubmissionTXN ST WITH (NOLOCK) ON st.MultipleSelectionID=ms.MultipleSelectionID                
        inner join SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID=ST.SubmissionID                
       where Sinner.CandidateID=S.CandidateID and Ms.ActionTaken=3 and sm.SubmissionStatus=2 and ms.ActionTakenDate<GETDATE()                
    )                     
   ,[OverallScore] AS [JobFitScore]         
   ,COUNT(S.SelectionID) OVER () TotalCount                
  FROM Selection S WITH (NOLOCK)                
   INNER JOIN SingleSelection SS WITH (NOLOCK)                 
    ON ss.SelectionID = S.SelectionID                
   LEFT JOIN(                
  SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID                 
    FROM IntensityDetailSelection WITH (NOLOCK)                 
    GROUP BY SelectionID                
   ) as Reviews on Reviews.SelectionID=S.SelectionID                
   LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)                 
    ON ins.IntensityDetailID=Reviews.IntensityDetailID                    
   INNER JOIN MultipleSelection MS WITH (NOLOCK)                 
    ON S.SelectionID = Ms.SelectionID AND Ms.ActionTaken=ss.ActionID                
   INNER JOIN CandidateMaster CM WITH (NOLOCK)                 
    ON S.CandidateID = CM.CandidateID         
      LEFT OUTER Join CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID        
        
   INNER JOIN RequirementMaster RM WITH (NOLOCK)                 
    ON S.RequirementID= RM.RequirementID                
   INNER JOIN UserMaster UM WITH (NOLOCK)                 
    ON um.UserID = Ms.UserID                 
   --submisison table                
   LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)                 
    ON sTxn.MultipleSelectionID= MS.MultipleSelectionID                
   LEFT JOIN SubmissionMaster SM WITH (NOLOCK)                 
    ON SM.SubmissionID= sTxn.SubmissionID                
   LEFT JOIN SubmissionComment SMC WITH (NOLOCK)                 
    ON SM.SubmissionID = SMC.SubmissionID                 
   LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK)                 
    ON PT.PayRateTypeID= SM.PayRateTypeID                
   --prospective ot under review table                   
   LEFT JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID= MS.MultipleSelectionID                
   LEFT JOIN ProspectiveMaster prsM WITH (NOLOCK) ON prsM.ProspectiveID= pTxn.ProspectiveID                
   LEFT JOIN PayRateTypeMaster prsPT WITH (NOLOCK) ON prsPT.PayRateTypeID= prsM.PayRateID                
                   
   LEFT JOIN RequirementRate RRATE WITH (NOLOCK) ON RRATE.RequirementID = S.RequirementID                
   LEFT JOIN PayRateTypeMaster RPT WITH (NOLOCK) ON RPT.PayRateTypeID= RRATE.PayRateTypeID                
   LEFT JOIN CurrencyMaster Cur WITH(NOLOCK) ON RM.CountryID = Cur.CountryID  AND Cur.IsActive = 1                  
         LEFT JOIN CandidateSourceMaster CSM WIth (NOLOCK) ON CM.CandidateSourceMasterID=CSM.CandidateSourceMasterID         
   LEFT JOIN Beta_vw_Candidate_Flags CF WITH (NOLOCK)                 
    ON CF.CandidateID = CM.CandidateID                
   LEFT JOIN Beta_vw_FlagCandidateList CCF WITH (NOLOCK)                 
    ON CCF.CandidateID = CM.CandidateID                
   LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK)                 
    ON Hired.CandidateID = s.CandidateID              
 LEFT JOIN AIDataLake.dbo.JobFitAnalysis JT WITH (NOLOCK) ON JT.CandidateID = CM.CandidateID and JT.RequirementID=RM.RequirementID                    
  WHERE S.CompanyID=@CompanyID                
   AND SS.ActionID in(2,3)                
   AND MS.ActionTaken in(2,3)                
   AND (        
        (@PermissionID = 0 AND NOT EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = S.CandidateID        
              AND cr.CompanyID = S.CompanyID        
        ))        
        OR        
        (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = S.CandidateID        
              AND cr.CompanyID = S.CompanyID        
        ))        
  )                
   AND ((@PendingAction=4 AND (sm.SubmissionID IS NULL OR                 
    (sm.SubmissionStatus=1 AND sm.IsRTS=1 AND ins.ResumeStatus IS NULL)                
     OR INS.ResumeStatus=4) )                
    OR (@PendingAction<>4 AND sm.SubmissionID IS NOT NULL AND ins.ResumeStatus IS NOT NULL   )                
    )                
                   
   AND S.RequirementID=@RequirementID                
   AND (                
     ( @SEARCH <> '""' and                 
      (                
       CONTAINS(( cm.FirstName,                
         cm.LastName,                
         cm.Email,                
  cm.Home,                
         cm.Work,                
         cm.Mobile,                
         cm.Mobile                
       ),@SEARCH)                
      OR EXISTS                      
       (Select 1 from CandidateResume CR WITH (NOLOCK)                 
        LEFT JOIN ResumeSkills RS WITH(NOLOCK)                 
         ON RS.ResumeID = CR.ResumeID                
        LEFT JOIN SkillDetail SD WITH(NOLOCK)                
         ON SD.SkillsID = RS.SkillsID                
        LEFT JOIN SkillMaster SM WITH(NOLOCK)                
         ON  SM.SkillID = SD.SkillID                
         WHERE CONTAINS(SkillName, @SEARCH)                
         and CR.CandidateID = CM.CandidateID)                
                      
                      
      OR                       
       CONTAINS(DisplayUserName, @Search )           
     OR         
      Contains(CR.ResumeContent,@Search)        
      )                
     )                
     OR                 
      (                
       (@SEARCH = '""' or @SEARCH is null) and 1=1                
      )                
     )     
   
)SELECT * FROM CTE              
WHERE ISNULL(PreviousSubmittedConfirmed, 0) >=               
    CASE WHEN @FilterBy IS NOT NULL and @FilterBy >0 THEN PreviousSubmittedConfirmed ELSE 0 END                
ORDER BY CandidateName                
OFFSET @firstRecord ROWS                
FETCH NEXT @PageSize ROWS ONLY;               
                
  SET NOCOUNT OFF                
 END TRY                
                
 BEGIN CATCH                
  EXEC uspErrorHandling                
 END CATCH;                
END

GO


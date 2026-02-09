
 CREATE FUNCTION [dbo].[Udf_GetAssessedCandidatesCountByID]    
 (    
--DECLARE    
    @ActionID INT = 1,    
    @RequirementID INT = 0,    
    @Search VARCHAR(2000) = '""',    
    @FilterBy BIT,    
    @CompanyID TINYINT = 1,    
    @IsSearchByArtieUser INT = 0    
 )    
 RETURNS INT    
 AS    
BEGIN    
    DECLARE @ArtieUser INT = (SELECT CAST(KeyValue AS INT) FROM AppConfig WITH (NOLOCK) WHERE KeyText = 'ArtieUser');    
    DECLARE @Count INT = 0 ;    
    
  
  
  
IF @IsSearchByArtieUser = 2  
BEGIN  
 Select         
    @Count = COUNT(CM.CandidateID)   
  FROM SourceAbled.Dbo.ResumeMatch RMc WITH (NOLOCK)       
  INNER JOIN SourceAbled.dbo.CandidateMaster CM WITH (NOLOCK) ON RMc.CandidateID = CM.CandidateID        
  INNER JOIN SourceAbled.dbo.CompanyMaster Company WITH (NOLOCK) ON Company.CompanyID = CM.CompanyID         
  LEFT JOIN SourceAbled.dbo.CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID=CCT.CandidateID        
  LEFT JOIN SourceAbled.dbo.Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID        
  LEFT JOIN SourceAbled.dbo.CandidateSalary CS WITH (NOLOCK) ON CS.CandidateID= CM.CandidateID        
  LEFT JOIN SourceAbled.dbo.CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID        
  LEFT JOIN [AIDataLake].[DBO].ResumeMatchDetail RMD WITH(NOLOCK) ON RMD.CandidateID=CM.CandidateID AND RMD.RequirementID=RMc.RequirementID        
  LEFT JOIN SourceAbled.dbo.PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= CS.PayRateTypeID        
  LEFT JOIN SourceAbled.dbo.CandidateVisa CV WITH (NOLOCK) ON CV.CandidateID = CM.CandidateID        
  LEFT JOIN SourceAbled.dbo.VisaMaster VM WITH (NOLOCK) ON VM.VisaID = CV.VisaID        
  WHERE rmc.RequirementID=@RequirementID   
  AND RMc.RequirementSourceID = 2   
  AND Company.CompanyID=@CompanyID        
  AND (        
    ( @SEARCH <> '""' and         
     (CONTAINS(( cm.FirstName,        
        cm.LastName,        
        cm.Email,        
        cm.Home,        
        cm.Work,        
        cm.Mobile,        
        cm.Mobile        
      ),@SEARCH)        
     OR EXISTS              
      (SELECT 1 FROM SourceAbled.dbo.CandidateResume CR WITH (NOLOCK)         
       LEFT JOIN SourceAbled.dbo.ResumeSkills RS WITH(NOLOCK)         
        ON RS.ResumeID = CR.ResumeID        
       LEFT JOIN SkillDetail SD WITH(NOLOCK)        
        ON SD.SkillsID = RS.SkillsID        
       LEFT JOIN SkillMaster SM WITH(NOLOCK)        
        ON  SM.SkillID = SD.SkillID        
        WHERE CONTAINS(SkillName, @SEARCH)        
        AND CR.CandidateID = CM.CandidateID)      
     OR         
      Contains(CR.ResumeContent,@Search)          
     )        
    )        
    OR (@SEARCH = '""' or @SEARCH is null) and 1=1)   
  
END  
ELSE  
BEGIN  
 ;WITH CTE AS    
    (    
 select ISNULL(ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL),CM.CandidateID) AS CandidateName      
   ,CM.Home      
   ,CM.Mobile      
   ,CM.Fax      
   ,CM.Work      
   ,CM.WorkExt      
   ,ms.ActionTakenDate      
   ,UM.DisplayUserName AS SubmittedBy      
   ,UM.UserID AS SubmittedByID      
   ,CM.CandidateID      
   ,S.RequirementID      
   ,S.SelectionID       
   ,(SELECT MAX(ms.MultipleSelectionID) from MultipleSelection MS WITH (NOLOCK)       
        inner join Selection Sinner WITH (NOLOCK) ON Sinner.SelectionID=Ms.SelectionID      
        inner join SubmissionTXN ST WITH (NOLOCK) ON st.MultipleSelectionID=ms.MultipleSelectionID      
        inner join SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID=ST.SubmissionID      
       where Sinner.CandidateID=S.CandidateID and Ms.ActionTaken=3 and sm.SubmissionStatus=2 and ms.ActionTakenDate<GETDATE()      
    )        
   as PreviousSubmittedConfirmed      
    FROM Selection S WITH (NOLOCK)    
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID    
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID    
    LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID      
 LEFT JOIN CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID      
    WHERE S.CompanyID = @CompanyID    
      AND SS.ActionID = @ActionID    
      AND MS.ActionTaken = @ActionID    
      AND S.RequirementID = @RequirementID    
       
   AND (      
    ( @SEARCH <> '""' AND @SEARCH is not null and       
     (CONTAINS(( cm.FirstName,      
        cm.LastName,      
        cm.Email,      
        cm.Home,      
        cm.Work,      
        cm.Mobile,      
        cm.Mobile      
      ),@SEARCH)      
     OR EXISTS            
      (SELECT 1 FROM CandidateResume CR WITH (NOLOCK)       
       LEFT JOIN ResumeSkills RS WITH(NOLOCK)       
        ON RS.ResumeID = CR.ResumeID      
       LEFT JOIN SkillDetail SD WITH(NOLOCK)      
        ON SD.SkillsID = RS.SkillsID      
       LEFT JOIN SkillMaster SM WITH(NOLOCK)      
        ON  SM.SkillID = SD.SkillID      
        WHERE CONTAINS(SkillName, @SEARCH)      
        AND CR.CandidateID = CM.CandidateID)      
           
     OR             
       CONTAINS(UM.DisplayUserName, @Search)      
     OR       
      Contains(CR.ResumeContent,@Search)        
     )      
    )      
    OR (@SEARCH = '""' or @SEARCH is null) and 1=1)      
   )    
    
    SELECT @Count = COUNT(1)    
    FROM CTE    
    WHERE ((@IsSearchByArtieUser = 1 AND SubmittedByID = @ArtieUser) OR (@IsSearchByArtieUser = 0 AND SubmittedByID <> @ArtieUser)    
      AND ISNULL(PreviousSubmittedConfirmed,0)>=      
    CASE WHEN @FilterBy IS NOT NULL THEN       
     PreviousSubmittedConfirmed      
    ELSE       
     0       
    END      
       
   );    
   
 END  
  
  
  
   RETURN @Count;    
END;

GO


CREATE PROCEDURE [Beta_usp_GetAll_AISuggestedSACandidates]    
/*    
Author  : Brijesh  
Created On : 21/11/2024  
Description : CandidateMatches Assessment details...............    
       
Note  :  @RequirementID is compulsory. If RequirementID is null or '' or 0 then No Result is shown.    
   EXEC  [dbo].[Beta_usp_CandidateMatches_Assessment] 1,50,1,NULL,'sumit'    
   EXEC  [dbo].[Beta_usp_CandidateMatches_Assessment] 1,50,1,33222,null    
   EXEC  [dbo].[Beta_usp_CandidateMatches_Assessment_ByAssesedUser] 1,20,1,8808,null,NULL,1,1    
-Change History     
--SR.No       Name             Date                 Changes                                         Reason    
--1		   Brijesh Dixit	  17-Jan-2025			 CAB 11220
*/    
--DECLARE    
@PageNo INT = 1    
,@PageSize INT = 20    
,@ActionID INT  =1    
,@RequirementID INT  =0      
,@Search VARCHAR(2000)='""'    
,@CompanyID TINYINT=NULL    
AS    
BEGIN    
 BEGIN TRY    
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON    
  IF (@SEARCH = '' OR @SEARCH IS NULL)    
   BEGIN     
    SET @SEARCH = '""';    
   END    
      
    
  DECLARE @firstRecord INT    
  SET @firstRecord = (@pageNo - 1) * @pageSize    
    
  DECLARE @OLat FLOAT,@OLong FLOAT    
  
     IF OBJECT_ID('tempdb..#TempCandidateIDs') IS NOT NULL          
        BEGIN          
            DROP TABLE #TempCandidateIDs;          
        END          
                  
        CREATE TABLE #TempCandidateIDs(ID INT IDENTITY (1,1),CandidateID INT);          
                  
        INSERT INTO #TempCandidateIDs(CandidateID)          
        Select RM.CandiDateID           
             FROM SourceAbled.Dbo.ResumeMatch RM WITH (NOLOCK)              
               WHERE rm.RequirementID=@RequirementID AND RM.RequirementSourceID = 2;      
  
   SELECT @OLat=zm.Latitude    
    ,@OLong=zm.Longitude     
    FROM RequirementMaster rm    
    INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID    
    INNER JOIN AddressMaster AM WITH (NOLOCK) ON am.AddressID=RL.AddressID    
    INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID    
    WHERE rm.RequirementID=@RequirementID    
      
   DECLARE @GEO1 GEOGRAPHY=NULL    
    
   --==================================================    
   IF @OLat IS NOT NULL AND @OLong IS NOT NULL    
    BEGIN    
     SET @geo1= GEOGRAPHY::Point(@OLat, @OLong, 4326)         
    END       
  
 SELECT COUNT(1) OVER () TotalCount,* from    
   (  
   Select     
   ISNULL(ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL),CM.CandidateID) AS CandidateName    
   ,CM.Home    
   ,CM.Mobile    
   ,CM.Fax    
   ,CM.Work    
   ,CM.WorkExt    
   --,ISNULL(PM.PriorityText,'--')AS PriorityText    
   --,PM.PriorityID    
   ,cs.MinSalary    
   ,cs.MaxSalary    
   ,PT.PayRateTypeText    
   ,CASE WHEN cs.IsNegotiable=1 THEN 'Negotiable/Open' END AS IsNegotiable    
   --,UM.DisplayUserName AS SubmittedBy    
   --,UM.UserID AS SubmittedByID    
   ,CM.CandidateID    
   --,S.RequirementID    
   --,S.SelectionID     
   ,CONCAT( AM.Latitude, ',',AM.Longitude) as CandidateLoc      
   ,CONCAT( @OLat,',',@OLong ) as RequirmentLoc       
   ,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK)     
    LEFT JOIN CallConversation cc WITH (NOLOCK)     
     ON cc.CallConversationID=cct.CallConversationID        
    WHERE cct.CandidateID= TCID.CandidateID and cct.RequirementID=@RequirementID     
    )      
   as CallConfirmed     
   --,(SELECT MAX(ms.MultipleSelectionID) from SourceAbled.dbo.MultipleSelection MS WITH (NOLOCK)     
   --     inner join SourceAbled.dbo.MultipleSelectionSelection Sinner WITH (NOLOCK) ON Sinner.SelectionID=Ms.SelectionID    
   --     inner join SourceAbled.dbo.MultipleSelectionSubmissionTXN ST WITH (NOLOCK) ON st.MultipleSelectionID=ms.MultipleSelectionID    
   --     inner join MultipleSelectionSubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID=ST.SubmissionID    
   --    where Sinner.CandidateID=TCID.CandidateID and Ms.ActionTaken=3 and sm.SubmissionStatus=2 and ms.ActionTakenDate<GETDATE()    
   -- )      
   ,0 as PreviousSubmittedConfirmed    
   --,CandidateFlagStatus=CF.candidateID    
   ,(select max(PortalID) from CandidatePortal WITH (NOLOCK) where PortalNameID=12 And CandidateID=CM.CandidateID) as Veterans      
   --,IsHired=case when Hired.CandidateID>0 then 1 else 0 end    
   ,ISNULL(VM.VisaName,' -- ') AS VisaStatus    
   ,( CASE WHEN EXISTS (SELECT 1 FROM CandidatePortal CP1  WITH (NOLOCK) WHERE CP1.PortalNameID in (19) And CP1.CandidateID = CM.CandidateID)    
        THEN 1 ELSE 0 END    
   ) as IsCandidateFromCareerSite    
   ,CASE WHEN @OLat IS NOT NULL THEN ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(AM.Latitude,0),ISNULL(AM.Longitude,0), 4326)))/ 1609.344, 2) ELSE 0 END  as Miles    
   ,ISNULL([Score],0) AS [Score]    
   ,CONCAT(    
                    CASE     
                        WHEN ISNULL(MustHaveSkillsMatched, '') <> '' THEN 'Must Have Skills: ' + MustHaveSkillsMatched + ' ;'     
                        ELSE ''     
                    END,    
                    CASE     
                        WHEN ISNULL(TechnicalSkillsMatched, '') <> '' THEN 'Technical Skills: ' + TechnicalSkillsMatched + ' ;'     
                        ELSE ''     
                    END,    
                    CASE     
                        WHEN ISNULL(NicetoHaveMatched, '') <> '' THEN 'Niceto Have Skills: ' + NicetoHaveMatched     
                        ELSE ''     
                    END    
                    ) AS MatchStatus
    
  FROM #TempCandidateIDs TCID WITH (NOLOCK)    
  INNER JOIN SourceAbled.dbo.CandidateMaster CM WITH (NOLOCK) ON TCID.CandidateID = CM.CandidateID    
  INNER JOIN SourceAbled.dbo.CompanyMaster Company WITH (NOLOCK) ON Company.CompanyID = CM.CompanyID     
  LEFT JOIN SourceAbled.dbo.CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID=CCT.CandidateID    
  LEFT JOIN SourceAbled.dbo.Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID    
  LEFT JOIN SourceAbled.dbo.CandidateSalary CS WITH (NOLOCK) ON CS.CandidateID= CM.CandidateID    
  LEFT JOIN SourceAbled.dbo.CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID    
  LEFT JOIN SourceAbled.dbo.ResumeMatch RSM WITH(NOLOCK) ON RSM.CandidateID=CM.CandidateID AND RSM.RequirementID=@RequirementID     
  LEFT JOIN [AIDataLake].[DBO].ResumeMatchDetail RMD WITH(NOLOCK) ON RMD.CandidateID=CM.CandidateID AND RMD.RequirementID=@RequirementID    
  LEFT JOIN SourceAbled.dbo.PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= CS.PayRateTypeID    
  LEFT JOIN SourceAbled.dbo.CandidateVisa CV WITH (NOLOCK) ON CV.CandidateID = CM.CandidateID    
  LEFT JOIN SourceAbled.dbo.VisaMaster VM WITH (NOLOCK) ON VM.VisaID = CV.VisaID    
    
  WHERE Company.CompanyID=@CompanyID    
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
   )mmss    
   order by CandidateID DESC     
    Offset @firstRecord ROWS       
    FETCH NEXT @pageSize rows ONLY   

  select dbo.Udf_GetAssessedCandidatesCountByID(1, @RequirementID, @Search, 0, @CompanyID, 1) as ArtieCount, 
  dbo.Udf_GetAssessedCandidatesCountByID(1, @RequirementID, @Search, 0, @CompanyID, 0) as RecruiterCount;

 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO


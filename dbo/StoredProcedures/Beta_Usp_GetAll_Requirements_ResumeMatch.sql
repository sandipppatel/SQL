CREATE PROCEDURE [Beta_Usp_GetAll_Requirements_ResumeMatch]    
-- =============================================    
-- Author      : Brijesh Kumar
-- Create date : 30-05-2024    
-- Description : Get all requirments from ResumeMatch       
-- EXEC [Beta_Usp_GetAll_Requirements_ResumeMatch] @CandidateID = 2502467    
-- ==============================================    
--DECLARE    
@PageNo INT= 1    
,@PageSize INT= 20     
,@CandidateID INT = 0     
,@CompanyID INT= 1    
,@OrderBy VARCHAR(50)   = 'CreatedDate'    
,@SortBy VARCHAR(5)    = 'DESC'    
,@StatusID INT = 0    
    
AS    
BEGIN    
 BEGIN TRY    
  -- SET NOCOUNT ON added to prevent extra result sets from    
  SET NOCOUNT ON;    
  DECLARE @FirstRec INT    
  SELECT @FirstRec = (@PageNo - 1) * @PageSize    
      
    
    IF @StatusID IS NULL      
  BEGIN      
   SET @StatusID = 1     
  END     
    
        IF OBJECT_ID('tempdb..#TempRequirementIDs') IS NOT NULL    
        BEGIN    
            DROP TABLE #TempRequirementIDs;    
        END    
            
        CREATE TABLE #TempRequirementIDs(ID INT IDENTITY (1,1),RequirementID INT);    
            
        INSERT INTO #TempRequirementIDs(RequirementID)    
        Select RM.RequirementID     
             FROM ResumeMatch RM WITH (NOLOCK)    
             INNER JOIN RequirementStatusTXN RMM WITH (NOLOCK) ON RM.RequirementID=RMM.RequirementID    
               WHERE RM.CandidateID=@CandidateID AND ((@StatusID = 0 and RMM.StatusID = 1)  OR (@StatusID > 0 and RMM.StatusID = @StatusID))      
    
         
      
 SELECT  RM.RequirementID,     
  RequirementCode = CASE WHEN (CLM.ClientName like '%ITCS%' AND (RM.ClientJobCode IS NOT NULL OR RM.ClientJobCode <> '')) THEN RM.RequirementCode +' - '+ RM.ClientJobCode ELSE RM.RequirementCode END, -- FOR DOITT - ITCS4 client    
  COALESCE(CM.CityName+',', '')+ COALESCE(SM.StateShortName+',', '') + ISNULL(ZCM.ZIPCode, '') AS RequirementAddress,    
  JT.JobTitleText,    
  CLM.ClientName,    
  RD.CreatedDate,    
  RD.ModifiedDate,    
  STUFF((SELECT ', '+  SearchString FROM RequirementSearchString RSS WITH (NOLOCK)     
  -----START Added by Nehal T - 06/12/2017 ----    
  WHERE RequirementSearchStringID IN    
    (    
    SELECT MIN(RequirementSearchStringID)    
    FROM RequirementSearchString RSSS  WITH(NOLOCK)    
    WHERE RSSS.RequirementID = RM.RequirementID    
    GROUP BY SearchString    
    )    
  --WHERE RSS.RequirementID = RM.RequirementID     
  ----------------------------------------------    
  FOR XML PATH('')),1,1,'')    
  as SearchString,    
  RUC.RequirementUpdateClientText,    
  --RR.BillRateFromClient,     
  --RR.PayRateToCandidate,    
  isnull(FORMAT(RM.DueDate,'MM/dd/yyyy'),FORMAT(RM.RequirementCloseTentativeDate,'MM/dd/yyyy')) AS RequirementCloseTentativeDate,    
  Owners=STUFF((SELECT ', '+  UM.DisplayUserName FROM RequirementAssignTxn RAS WITH (NOLOCK)     
   INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=RAS.USERID WHERE ras.IsRequirementAssignedActive=1 AND  RAS.RequirementID = RM.RequirementID FOR XML PATH('')),1,1,'')    
  ,ISNULL(TSubmission.TotalSubmission,0) AS TotalSubmission,    
  ISNULL(RTS.ReadyToSubmit,0) ReadyToSubmit,    
  ISNULL(ASb.ActiveSubmission,0) ActiveSubmission,     
  ISNULL(CASE     
  WHEN PositionsOpened = 0    
   OR PositionsOpened IS NULL    
  THEN CASE     
     WHEN Slots = 0    
      OR Slots IS NULL    
      THEN 1 - ( ISNULL(ASb.ActiveSubmission,0) )    
     ELSE Slots - ( ISNULL(ASb.ActiveSubmission,0) )    
     END    
  ELSE CASE     
    WHEN Slots = 0    
     OR Slots IS NULL    
     THEN PositionsOpened - ( ISNULL(ASb.ActiveSubmission,0) )    
    ELSE (PositionsOpened * Slots) - ( ISNULL(ASb.ActiveSubmission,0) )    
    END    
  END,0) AS RequiredSubmission        
  ,ReqPriorSort.IsPriority    
  ,Approved=CONVERT(BIT,(CASE WHEN RUT.IsTLApproved=1 and Rut.IsRCApproved=1 THEN 1 ELSE 0 END))    
  ,ST.StatusName     
  ,CASE WHEN  RM.DueDate IS NOT NULL THEN    
    FORMAT(RM.DueDate, 'MM/dd/yyyy')     
    ELSE '-' END as DueDate    
  ,IsPipelineReq=case when EXISTS(Select 1 from RequirementPipelineTxn  WITH(NOLOCK)    
               WHERE PipeLinedRequirementID=rm.RequirementID)    
       then 1 else 0 end    
  ,TotalRejected=vRJT.TotalRejected    
  ,CallConfirmedOnPriority = (         
    SELECT count(0) from Selection S with (nolock)        
    left join (select CandidateID,RequirementID,count(0) as cnt from     
     CandidateCallConversationTxn cct WITH (NOLOCK)    
     group by CandidateID,RequirementID    
     )CCall on   CCall.CandidateID=s.CandidateID and CCall.RequirementID = s.RequirementID    
     where s.PriorityID=1 and s.RequirementID=rm.RequirementID and CCall.cnt is null    
       )    
     ,SUM(CASE WHEN (         
    SELECT count(0) from Selection S with (nolock)        
    left join (select CandidateID,RequirementID,count(0) as cnt from     
     CandidateCallConversationTxn cct WITH (NOLOCK)    
     group by CandidateID,RequirementID    
     )CCall on   CCall.CandidateID=s.CandidateID and CCall.RequirementID = s.RequirementID    
     where s.PriorityID=1 and s.RequirementID=rm.RequirementID and CCall.cnt is null    
       ) >= 1 THEN 1 ELSE 0 END) OVER() AS CallConfirmedOnPriorityCount    
    ,SUM(CASE WHEN  DATEDIFF(hh,RD.CreatedDate,GETDATE()) >= 24 and ISNULL(TSubmission.TotalSubmission,0)  = 0 then 1 else 0 end) OVER() Requirement24hrswith0Submissions    
    ,SUM(CASE WHEN  DATEDIFF(hh,RD.CreatedDate,GETDATE()) <= 24 THEN 1 ELSE 0 END ) OVER() Requirement24hrswithHighPriority    
    ,SUM(CASE WHEN RUT.IsTLApproved=1 and Rut.IsRCApproved=1 THEN 0 ELSE 1 END)  OVER() ApprovedCount    
    ,SUM(CASE WHEN ReqPriorSort.IsPriority = 1 THEN 1 ELSE 0 END) OVER() IsPriorityCount        
    
    ,RequirementPriorityComments=STUFF((SELECT '+, '+  RPS.Comments + '--' + CONVERT(VARCHAR, RPS.PriorityDateFrom, 101) FROM RequirementPriorityStartDate RPS WITH (NOLOCK)     
   WHERE RPS.RequirementID = RM.RequirementID ORDER BY RPS.PriorityID DESC FOR XML PATH('')),1,2,''), COUNT(0) OVER() AS TotalCount    
  FROM #TempRequirementIDs bsm     
            INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID=rm.RequirementID    
      LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID    
      LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
      LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID    
      LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID    
      LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID    
      LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID    
      JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID         
      JOIN ClientAccountType CATM WITH(NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID    
      LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID     
      LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID          
      LEFT OUTER JOIN RequirementUpdateClient RUC WITH (NOLOCK) ON RUC.RequirementID = RM.RequirementID          
      LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID          
      LEFT OUTER  JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID    
      LEFT OUTER  JOIN StatusMaster ST WITH(NOLOCK) ON RST.StatusID = ST.StatusID    
      LEFT OUTER JOIN vw_TotalSubmission TSubmission WITH(NOLOCK) ON TSubmission.RequirementID = RM.RequirementID       
      LEFT OUTER JOIN vw_ReadyToSubmit RTS WITH(NOLOCK) ON RTS.RequirementID = RM.RequirementID     
      LEFT OUTER JOIN vw_ActiveSubmission ASb WITH(NOLOCK) ON ASb.RequirementID = RM.RequirementID      
      LEFT OUTER JOIN vw_TotalRejected vRJT WITH(NOLOCK) ON vRJT.RequirementID = RM.RequirementID      
      LEFT OUTER JOIN     
     (    
      SELECT  RequirementID, MAX(PriorityDateFrom)AS PriorityDateFrom,IsPriority FROM RequirementPriorityStartDate WITH (NOLOCK) WHERE IsPriority=1     
      GROUP BY RequirementID,IsPriority      
     )ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID    
   ORDER BY         
      CASE WHEN @OrderBy = 'RequirementID' and @SortBy='ASC' THEN RM.RequirementID    
       END ASC,    
      CASE WHEN @OrderBy = 'RequirementID' and @SortBy='DESC' THEN RM.RequirementID    
       END DESC,    
       CASE WHEN @OrderBy = 'CreatedDate' and @SortBy='ASC' THEN RM.CreatedDate    
       END ASC,    
      CASE WHEN @OrderBy = 'CreatedDate' and @SortBy='DESC' THEN RM.CreatedDate    
       END DESC,    
       CASE WHEN @OrderBy = 'RequirementCode' and @SortBy='ASC' THEN RM.RequirementCode    
       END ASC,    
      CASE WHEN @OrderBy = 'RequirementCode' and @SortBy='DESC' THEN RM.RequirementCode    
       END DESC    
       OFFSET @FirstRec Rows    
    FETCH NEXT @PageSize Rows ONLY    
    OPTION (RECOMPILE);      
    
    SET NOCOUNT OFF;    
 END TRY    
   BEGIN CATCH    
  EXEC dbo.uspErrorHandling    
   END CATCH;    
END

GO


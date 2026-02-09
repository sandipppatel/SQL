CREATE PROCEDURE [Usp_Report_RequirementManagement_1]  
 /*  
Author  : Haresh   
Creared ON. : 30/09/2015  
Description : Requirement Management............  
Parameter : Exec [dbo].[Usp_Report_RequirementManagement]   
    @PageNo  = 1,  
    @PageSize  = 100,  
    @ClientID  = 0,  
    @StartDate  = '01/01/2015',  
    @EndDate = '12/31/2015'   
*/  
 @PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@ClientID INT = NULL  
 ,@RequirementID INT = null--10426  
 ,@StartDate DATETIME =NULL --N'01/01/2014'  
 ,@EndDate DATETIME =NULL --N'01/15/2014'  
 ,@IsExport BIT =0  
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON  
  declare @cnt int=1  
  IF @PageSize IS NULL  
   SET @PageSize = 10  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  IF @StartDate IS NULL  
  BEGIN  
   SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 90, GETDATE()))  
  END  
  
    
  IF @EndDate IS NULL  
  BEGIN  
   SET @EndDate = GETDATE()  
  END;  
  IF @RequirementID =0  
  BEGIN  
   SET @RequirementID= NULL  
  END;  
  print @StartDate  
  print @endDate  
  --==============select requirement based on param================  
  IF OBJECT_ID('tempdb..#TempReq') IS NOT NULL  
  BEGIN  
   DROP TABLE #TempReq  
  END  
  
  CREATE TABLE #TempReq (RequirementID INT)  
  
  --================end of selection==================  
  ---=================================================  
  IF @RequirementID is null   
   BEGIN  
    print '@RequirementID  is null'  
        
     Insert into #TempReq  
     SELECT RM.RequirementID  
      FROM RequirementMaster RM WITH (NOLOCK)  
      INNER JOIN  RequirementDates RD WITH (NOLOCK) ON rD.RequirementID= RM.RequirementID  
      LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID  
      INNER JOIN (  
       SELECT DISTINCT RequirementID  
       FROM Selection S WITH (NOLOCK)  
       INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
       WHERE MS.ActionTaken >= 4  
       ) AS ExisSelection ON ExisSelection.RequirementID = RM.RequirementID  
      WHERE RM.ClientID = case when @ClientID=0 then rm.ClientID else ISNULL(@ClientID, RM.ClientID) end  
       and RD.ModifiedDate BETWEEN @StartDate AND @EndDate  
           
   END  
  ELSE  
   BEGIN  
        
     Insert into #TempReq  
     Select RequirementID   
      from RequirementMaster RM WITH (NOLOCK)   
       where RM.RequirementID=@RequirementID  
           
   END  
  ---=================================================  
   
  ---=================================================  
  IF (@IsExport = 0)  
  BEGIN  
   IF (@RequirementID IS NULL)  
   BEGIN  
    SELECT RM.RequirementID  
     ,RM.RequirementCode  
     ,CM.ClientName  
     ,JTM.JobTitleText  
     ,isnull(RR.BillRateFromClient, 0) AS BillRateFromClient  
     ,isnull(RR.PayRateToCandidate, 0) AS PayRateToCandidate  
     ,RM.PositionsOpened  
     ,RM.Slots  
     ,isnull(umAMTxn.DisplayUserName, '--') AS AccountManager  
     ,isnull(umRCTxn.DisplayUserName, '--') AS ResourceCoordinator  
     ,isnull(CCT.ClientContactName, '--') AS ClientContactName  
     ,convert(varchar(15), isnull(RD.CreatedDate, getdate()),101) AS CreatedDate  
     ,COUNT(RM.RequirementID) OVER () AS TotalCount  
     ,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1) END)) * 100  AS MarkUp  
     ,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(RR.BillRateFromClient, 1) END)) * 100 AS GrossMargin  
    FROM #TempReq TT  
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON TT.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN RequirementUserTxn ruTxn WITH (NOLOCK) ON ruTxn .RequirementID = RM.RequirementID      LEFT OUTER JOIN UserMaster umAMTxn WITH (NOLOCK) ON umAMTxn.UserID = ruTxn .AccountManager  
    LEFT OUTER JOIN UserMaster umRCTxn WITH (NOLOCK) ON umRCTxn.UserID = ruTxn.ResourceCoordinator  
    LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID  
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
    LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON Rm.RequirementID = Rd.RequirementID  
    LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID  
    ORDER BY RM.RequirementID Offset @firstRecord rows  
  
    FETCH NEXT @pageSize rows ONLY  
    OPTION (RECOMPILE);  
   END  
   ELSE  
   BEGIN  
    SELECT S.SelectionID  
     ,TT.RequirementID  
     ,CM.CandidateID       
      ,(  
      SELECT max(ActionTakenDate)  
      FROM MultipleSelection WITH (NOLOCK)  
      WHERE SelectionID = S.SelectionID  
       AND ActionTaken = SS.ActionID  
      ) AS ActionTakenDate  
     ,AM.ActionName  
     ,isnull(CM.FirstName, '') + ' ' + isnull(CM.LastName, '') AS CandidateName  
     ,CM.Email  
     ,CASE   
      WHEN MS.ActionTaken = 7  
       THEN OAM.BillRateFromClient  
      ELSE CASE   
        WHEN MS.ActionTaken = 6  
         THEN ORM.BillRateFromClient  
        ELSE CASE   
          WHEN MS.ActionTaken = 2  
           THEN PM.Amount  
          ELSE SM.BillRateFromClient  
          END  
        END  
      END AS BillRateFromClient  
     ,CASE   
      WHEN MS.ActionTaken = 7  
       THEN OAM.PayRateToCandidate  
      ELSE CASE   
        WHEN MS.ActionTaken = 6  
         THEN ORM.PayRateToCandidate  
        ELSE CASE   
          WHEN MS.ActionTaken = 2  
           THEN PM.Amount  
          ELSE SM.BillRateFromClient  
          END  
        END  
      END AS PayRateToCandidate  
     ,PTM.PayRateTypeText as PayRateType  
     ,isnull((  
       SELECT UM.DisplayUserName  
       FROM MultipleSelection MS WITH (NOLOCK)  
       INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID  
       WHERE SelectionID = S.SelectionID  
        AND ActionTaken = SS.ActionID  
       ), '') AS ActionBy  
    ,CM.Home  
    ,CM.Mobile  
    ,CM.Fax  
    ,CM.Work  
    ,CM.WorkExt  
    ,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1) END)) * 100  AS MarkUp  
    ,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(RR.BillRateFromClient, 1) END)) * 100 AS GrossMargin      
               
    FROM #TempReq TT  
    INNER JOIN RequirementMaster rm ON TT.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN Selection S WITH (NOLOCK) ON TT.RequirementID = S.RequirementID  
    LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
     AND MS.ActionTaken = CASE   
      WHEN SS.ActionID = 4  
       OR SS.ActionID = 5  
       OR SS.ActionID = 9  
       OR SS.ActionID = 10  
       THEN 3  
      ELSE CASE   
        WHEN SS.ActionID = 8  
         THEN 2  
        ELSE SS.ActionID  
        END  
      END  
    LEFT OUTER JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID = MS.MultipleSelectionID  
    LEFT OUTER JOIN ProspectiveMaster PM WITH (NOLOCK) ON PM.ProspectiveID = pTxn.ProspectiveID  
    LEFT OUTER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID = MS.MultipleSelectionID  
    LEFT OUTER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID  
    LEFT OUTER JOIN OfferAcceptedTXN ocTxn WITH (NOLOCK) ON ocTxn.MultipleSelectionID = MS.MultipleSelectionID  
    LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON ocTxn.OfferAcceptedID = OAM.OfferAcceptedID  
    LEFT OUTER JOIN OfferReceivedTXN rcTxn WITH (NOLOCK) ON rcTxn.MultipleSelectionID = MS.MultipleSelectionID  
    LEFT OUTER JOIN OfferReceivedInformation ORM WITH (NOLOCK) ON orm.OfferReceivedID = rcTxn.OfferReceivedID  
    LEFT OUTER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID  
    LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID  
    LEFT OUTER JOIN PayRateTypeMaster PTM WITH (NOLOCK) ON   
     PTM.PayRateTypeID=  
     CASE WHEN MS.ActionTaken = 7  
      THEN OAM.PayRateTypeID  
     ELSE CASE WHEN MS.ActionTaken = 6  
      THEN ORM.PayRateTypeID  
     ELSE CASE WHEN MS.ActionTaken = 2  
       THEN PM.PayRateID  
     ELSE SM.PayRateTypeID  
         END  
      END  
     END   
    WHERE isnull(SS.ActionID, 0) >= 3  
   END  
  END  
  ELSE  
  BEGIN  
   print 'export'  
   --;WITH final  
   --AS (  
    SELECT RM.RequirementCode  
     ,CM.ClientName  
     ,JTM.JobTitleText  
     ,isnull(RR.BillRateFromClient, 0) AS BillRateFromClient  
     ,isnull(RR.PayRateToCandidate, 0) AS PayRateToCandidate  
     ,RM.PositionsOpened  
     ,RM.Slots  
     ,isnull(umAMTxn.DisplayUserName, '--') AS AccountManager  
     ,isnull(umRCTxn.DisplayUserName, '--') AS ResourceCoordinator  
     ,isnull(CCT.ClientContactName, '--') AS ClientContactName  
     ,convert(VARCHAR(15), isnull(RD.CreatedDate, getdate()), 101) AS CreatedDate  
     ,OwnerName = isnull(STUFF((  
        SELECT ',' + UM.DisplayUserName  
        FROM RequirementAssignTxn RAT  
        INNER JOIN UserMaster UM ON UM.UserID = RAT.UserID  
        WHERE RAT.RequirementID = RM.RequirementID  
         AND RAT.IsRequirementAssignedActive = 1  
        FOR XML PATH('')  
        ), 1, 1, ''), '')  
     ,(  
     SELECT max(ActionTakenDate)  
     FROM MultipleSelection WITH (NOLOCK)  
     WHERE SelectionID = S.SelectionID  
      AND ActionTaken = SS.ActionID  
     ) AS ConfirmationDate  
    ,AM.ActionName  
    ,isnull(CNM.FirstName, '') + ' ' + isnull(CNM.LastName, '') AS CandidateName  
    ,CM.Email  
    ,CASE   
     WHEN MS.ActionTaken = 7  
      THEN OAM.BillRateFromClient  
     ELSE CASE   
       WHEN MS.ActionTaken = 6  
        THEN ORM.BillRateFromClient  
       ELSE CASE   
         WHEN MS.ActionTaken = 2  
          THEN PM.Amount  
         ELSE SM.BillRateFromClient  
         END  
       END  
     END AS BillRate  
    ,CASE   
     WHEN MS.ActionTaken = 7  
      THEN OAM.PayRateToCandidate  
     ELSE CASE   
       WHEN MS.ActionTaken = 6  
        THEN ORM.PayRateToCandidate  
       ELSE CASE   
         WHEN MS.ActionTaken = 2  
          THEN PM.Amount  
         ELSE SM.BillRateFromClient  
         END  
       END  
     END AS PayRate  
    ,isnull((  
      SELECT UM.DisplayUserName  
      FROM MultipleSelection MS WITH (NOLOCK)  
      INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID  
      WHERE SelectionID = S.SelectionID  
       AND ActionTaken = SS.ActionID  
      ), '') AS ActionBy  
    ,CNM.Home  
    ,CNM.Mobile  
    ,CNM.Fax  
    ,CNM.Work  
    ,CNM.WorkExt  
    ,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR. PayRateToCandidate AS decimal(8,2)) = 0.00 Then 1 ELSE isnull(RR.PayRateToCandidate, 1) END)) * 100  AS MarkUp  
    ,(Convert(decimal(8,2),(isnull(RR.BillRateFromClient, 0) - isnull(RR.PayRateToCandidate, 0)) / Case WHEN CAST(RR.BillRateFromClient AS decimal(8,2)) = 0.00 Then 1 ELSE  isnull(RR.BillRateFromClient, 1) END)) * 100 AS GrossMargin      
    FROM #TempReq TT  
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON TT.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN RequirementUserTxn rmUserTxn WITH (NOLOCK) ON rmUserTxn .RequirementID = RM.RequirementID  
    LEFT OUTER JOIN UserMaster umAMTxn WITH (NOLOCK) ON umAMTxn.UserID = rmUserTxn.AccountManager  
    LEFT OUTER JOIN UserMaster umRCTxn WITH (NOLOCK) ON umRCTxn.UserID = rmUserTxn.AccountManager  
    LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID  
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID  
    LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
    LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON Rm.RequirementID = Rd.RequirementID  
    LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID  
   -- )  
   --SELECT FF.*  
    --,(  
    -- SELECT max(ActionTakenDate)  
    -- FROM MultipleSelection WITH (NOLOCK)  
    -- WHERE SelectionID = S.SelectionID  
    --  AND ActionTaken = SS.ActionID  
    -- ) AS ActionTakenDate  
    --,AM.ActionName  
    --,isnull(CM.FirstName, '') + ' ' + isnull(CM.LastName, '') AS CandidateName  
    --,CM.Email  
    --,CASE   
    -- WHEN MS.ActionTaken = 7  
    --  THEN OAM.BillRateFromClient  
    -- ELSE CASE   
    --   WHEN MS.ActionTaken = 6  
    --    THEN ORM.BillRateFromClient  
    --   ELSE CASE   
    --     WHEN MS.ActionTaken = 2  
    --      THEN PM.Amount  
    --     ELSE SM.BillRateFromClient  
    --     END  
    --   END  
    -- END AS BillRateFromClient  
    --,CASE   
    -- WHEN MS.ActionTaken = 7  
    --  THEN OAM.PayRateToCandidate  
    -- ELSE CASE   
    --   WHEN MS.ActionTaken = 6  
    --    THEN ORM.PayRateToCandidate  
    --   ELSE CASE   
    --     WHEN MS.ActionTaken = 2  
    --      THEN PM.Amount  
    --     ELSE SM.BillRateFromClient  
    --     END  
    --   END  
    -- END AS PayRateToCandidate  
    --,isnull((  
    --  SELECT UM.DisplayUserName  
    --  FROM MultipleSelection MS WITH (NOLOCK)  
    --  INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID  
    --  WHERE SelectionID = S.SelectionID  
    --   AND ActionTaken = SS.ActionID  
    --  ), '') AS ActionBy  
   --FROM final FF  
   LEFT OUTER JOIN Selection S WITH (NOLOCK) ON RM.RequirementID = S.RequirementID  
   LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
   LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
    AND MS.ActionTaken = CASE   
     WHEN SS.ActionID = 4  
      OR SS.ActionID = 5  
      OR SS.ActionID = 9  
      OR SS.ActionID = 10  
      THEN 3  
     ELSE CASE   
       WHEN SS.ActionID = 8  
        THEN 2  
       ELSE SS.ActionID  
       END  
     END  
   LEFT OUTER JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID = MS.MultipleSelectionID  
   LEFT OUTER JOIN ProspectiveMaster PM WITH (NOLOCK) ON PM.ProspectiveID = pTxn.ProspectiveID  
   LEFT OUTER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID = MS.MultipleSelectionID  
   LEFT OUTER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID  
   LEFT OUTER JOIN OfferAcceptedTXN ocTxn WITH (NOLOCK) ON ocTxn.MultipleSelectionID = MS.MultipleSelectionID  
   LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON ocTxn.OfferAcceptedID = OAM.OfferAcceptedID  
   LEFT OUTER JOIN OfferReceivedTXN rcTxn WITH (NOLOCK) ON rcTxn.MultipleSelectionID = MS.MultipleSelectionID  
   LEFT OUTER JOIN OfferReceivedInformation ORM WITH (NOLOCK) ON orm.OfferReceivedID = rcTxn.OfferReceivedID  
   LEFT OUTER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID  
   LEFT OUTER JOIN CandidateMaster CNM WITH (NOLOCK) ON CNM.CandidateID = S.CandidateID  
   WHERE isnull(SS.ActionID, 0) >= 3  
  END  
  ---=================================================  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO


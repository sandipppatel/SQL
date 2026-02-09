CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_SubmissionList]     
/*    
 Author  : Nehal    
 Created On : 01/18/2022    
 Description : SPBoard Submission details.............    
 Changed History ------------------------------------------------------------------------    
 SRNo. Date.    Modifier  Description                                                                                                                                                                  
 1  06-06-2023   Sandip Patel.   Added instensity id in query.  
 2          07-June-2024       Srishti Gaur      Added a check for statusId CABID:10493     
 3          10-June-2024       Srishti Gaur      Added a check for statusId CABID:10533     
 4 19-Sep-2024 Drashti Patel  Added paging in IF(@DateDiff < 32)    
*/    
 @PageNo INT = 1    
 ,@PageSize INT = 10    
 ,@ActionID int=0    
 ,@StartDate DATETIME = NULL    
 ,@EndDate DATETIME = NULL    
     
 ,@SubmissionStatus INT=1    
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON    
    
  CREATE TABLE #AllReqIDs(RequirementID INT);    
  INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);    
    
  CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]    
    ON #AllReqIDs ([RequirementID]);    
      
  IF @PageSize IS NULL    
   BEGIN    
    SET @PageSize = 10    
   END    
  IF @ActionID=0 OR @ActionID IS NULL    
   BEGIN    
    SET @ActionID=2    
   END     
      
  DECLARE @firstRecord INT    
  SET @firstRecord = (@pageNo - 1) * @pageSize     
      
  IF @StartDate IS NULL    
  BEGIN    
   SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))    
  END    
    
  IF @EndDate IS NULL    
  BEGIN    
   SET @EndDate = GETDATE()    
  END;    
    
  DECLARE @DateDiff INT = 0;    
  SET @DateDiff = DATEDIFF(DAY, @StartDate, @EndDate)    
    
  IF(@DateDiff < 32)    
  BEGIN     
   SELECT     
    vwsm.RequirementID    
    ,vwsm.ClientName    
    ,ISNULL(cct.ClientContactName,'--') as ClientContactName    
    ,ISNULL(cct.ContactNumber,'') as ContactNumber    
    ,vwsm.RequirementCode    
    ,REQAD.BaseAddress as RequirementLocation        
    ,JTM.JobTitleText        
    ,CM.CandidateID    
    ,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName    
    ,CM.Email    
    ,CM.Home    
    ,CM.Mobile    
    ,CM.Fax    
    ,CM.Work    
    ,CM.WorkExt    
    ,Ad.BaseAddress as CandidateLocation    
    
    ,am.ActionName as CurrentAction    
    ,convert(varchar(12),vwsm.ActionTakenDate,101)as ActionTakenDate    
    ,UM.DisplayUserName as SubmittedBy        
    ,SubmissionStatus=CASE WHEN vwsm.SubmissionStatus=1 THEN 'Pending'     
      WHEN vwsm.SubmissionStatus=2 THEN 'Submit'     
      ELSE     
       'Pending for review'    
      END     
    ,ResumeStatus= --'Ready For Submit'    
    CASE WHEN ins.ResumeStatus=1 THEN 'Accept'    
      WHEN ins.ResumeStatus = 2 THEN 'Hold Off'    
      WHEN ins.ResumeStatus = 3 THEN 'Reject'    
      WHEN ins.ResumeStatus = 4 THEN 'Pending Action'    
      WHEN ins.ResumeStatus = 5 THEN 'Under Review'    
      WHEN ins.ResumeStatus = 6 THEN 'Ready For Submit'    
      WHEN ins.ResumeStatus = 7 THEN 'Submitted'    
      ELSE    
       'Pending Action'    
      END     
    ,COUNT(vwsm.MultipleSelectionID) OVER() TotalCount    
   FROM [dbo].[VW_Submission] vwsm  WITH(NOLOCK)  
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON vwsm.CandidateID = CM.CandidateID    
    LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwsm.RequirementID     
    LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID     
    
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwsm.JobTitleID    
    INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = vwsm.ClientID    
    LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID = vwsm.RequirementID    
    LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID    
    INNER JOIN ActionMaster AM WITH (NOLOCK) ON vwsm.ActionID = AM.ActionID    
    LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID = vwsm.RequirementID        
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = vwsm.ActionTakenByUserID     
    LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID = CM.CandidateID    
    LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX.AddressID    
    LEFT JOIN(    
     SELECT SelectionID, max(IntensityDetailID) AS IntensityDetailID     
      FROM IntensityDetailSelection WITH (NOLOCK)     
      GROUP BY SelectionID    
     ) AS Reviews ON Reviews.SelectionID = vwsm.SelectionID    
    LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)     
     ON ins.IntensityDetailID=Reviews.IntensityDetailID    
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwsm.RequirementID    
   WHERE vwsm.SubmissionStatus = @SubmissionStatus and      
      ((@SubmissionStatus <> 1 and 1 = 1) OR (@SubmissionStatus =1 and vwsm.IntensityStatusID  = 6 ))    
    AND CAST(vwsm.ActionTakenDate as  DATE) BETWEEN CAST(@StartDate  AS DATE)    
       AND CAST(@EndDate  AS DATE)    
    AND Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533   
        AND vwsm.SubmissionStatus = 2        
              
   ORDER BY vwsm.MultipleSelectionID ASC   
   Offset @firstRecord ROWS    
   FETCH NEXT @pageSize ROWS only OPTION(RECOMPILE);   
  END    
  ELSE    
   BEGIN    
    SELECT     
    vwsm.RequirementID    
    ,vwsm.ClientName    
    ,ISNULL(cct.ClientContactName,'--') as ClientContactName    
    ,ISNULL(cct.ContactNumber,'') as ContactNumber    
    ,vwsm.RequirementCode    
    ,REQAD.BaseAddress as RequirementLocation        
    ,JTM.JobTitleText    
        
    ,CM.CandidateID    
    ,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.EMAIL)AS CandidateName    
    ,CM.Email    
    ,CM.Home    
    ,CM.Mobile    
    ,CM.Fax    
    ,CM.Work    
    ,CM.WorkExt    
    ,Ad.BaseAddress as CandidateLocation    
    
    ,am.ActionName as CurrentAction    
    ,convert(varchar(12),vwsm.ActionTakenDate,101)as ActionTakenDate    
    ,UM.DisplayUserName as SubmittedBy        
    ,SubmissionStatus=CASE WHEN vwsm.SubmissionStatus=1 THEN 'Pending'     
      WHEN vwsm.SubmissionStatus=2 THEN 'Submit'     
      ELSE     
       'Pending for review'    
      END     
    ,ResumeStatus= --'Ready For Submit'    
    CASE WHEN ins.ResumeStatus=1 THEN 'Accept'    
      WHEN ins.ResumeStatus = 2 THEN 'Hold Off'    
      WHEN ins.ResumeStatus = 3 THEN 'Reject'    
      WHEN ins.ResumeStatus = 4 THEN 'Pending Action'    
      WHEN ins.ResumeStatus = 5 THEN 'Under Review'    
      WHEN ins.ResumeStatus = 6 THEN 'Ready For Submit'    
      WHEN ins.ResumeStatus = 7 THEN 'Submitted'    
      ELSE    
       'Pending Action'    
      END     
    ,COUNT(vwsm.MultipleSelectionID) OVER() TotalCount    
   FROM [dbo].[VW_Submission] vwsm WITH(NOLOCK)    
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON vwsm.CandidateID = CM.CandidateID    
    LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwsm.RequirementID     
    LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID     
    
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwsm.JobTitleID    
    INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = vwsm.ClientID    
    LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID = vwsm.RequirementID    
    LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID=rvm.ClientContactTxnID    
    INNER JOIN ActionMaster AM WITH (NOLOCK) ON vwsm.ActionID = AM.ActionID    
    LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID = vwsm.RequirementID        
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = vwsm.ActionTakenByUserID     
    LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID = CM.CandidateID    
    LEFT JOIN Beta_vw_AddressDetail Ad on Ad.AddressID = CCTX.AddressID    
    LEFT JOIN(    
     SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID     
      FROM IntensityDetailSelection WITH (NOLOCK)     
      GROUP BY SelectionID    
     ) AS Reviews ON Reviews.SelectionID = vwsm.SelectionID    
    LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)     
     ON ins.IntensityDetailID=Reviews.IntensityDetailID    
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwsm.RequirementID    
   WHERE vwsm.SubmissionStatus = @SubmissionStatus and     
      ((@SubmissionStatus <> 1 and 1 = 1) OR (@SubmissionStatus =1 and vwsm.IntensityStatusID  = 6 ))    
    AND CAST(vwsm.ActionTakenDate as DATE) BETWEEN CAST(@StartDate  AS DATE)    
       AND CAST(@EndDate  AS DATE)    
    AND Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533     
        AND vwsm.SubmissionStatus = 2               
                    
   ORDER BY vwsm.MultipleSelectionID ASC    
    Offset @firstRecord ROWS    
   FETCH NEXT @pageSize ROWS only OPTION(RECOMPILE);    
   END    
    
  DROP TABLE #AllReqIDs    
    
  SET NOCOUNT OFF    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO


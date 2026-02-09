
CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_ProspectiveList]         
/*        
 Author  : Nehal        
 Created On : 06/13/2022        
 Description : SPBoard Prospective details...............        
        
 Changed History ------------------------------------------------------------------------        
 SRNo. Date.    Modifier  Description                                                                                                                                                                      
 1  06-06-2023      Sandip Patel.   Change the view instead of vw_prospetive        
 2  07-June-2024    Srishti Gaur      Added a check for statusId CABID:10493         
 3  10-June-2024    Srishti Gaur      Added a check for statusId CABID:10533         
*/        
------DECLARE         
 @PageNo INT = 1        
 ,@PageSize INT = 10        
 ,@StartDate DATETIME = '2023-06-04'        
 ,@EndDate DATETIME = '2023-06-10'        
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] readonly        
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
    vwp.RequirementID            
    ,vwp.ClientName        
    ,ISNULL(cct.ClientContactName,'--') as ClientContactName        
    ,ISNULL(cct.ContactNumber,'') as ContactNumber        
    ,vwp.RequirementCode        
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
    ,convert(varchar(12),vwp.ActionTakenDate,101)as ActionTakenDate        
    ,UM.DisplayUserName as SubmittedBy         
    ,SubmissionStatus = 'Pending For Review'        
    ,ResumeStatus= 'Under Review'        
    --CASE WHEN ins.ResumeStatus=1 THEN 'Accept'        
    --  WHEN ins.ResumeStatus = 2 THEN 'Hold Off'        
    --  WHEN ins.ResumeStatus = 3 THEN 'Reject'        
    --  WHEN ins.ResumeStatus = 4 THEN 'Pending Action'        
    --  WHEN ins.ResumeStatus = 5 THEN 'Under Review'        
    --  WHEN ins.ResumeStatus = 6 THEN 'Ready For Submit'        
    --  WHEN ins.ResumeStatus = 7 THEN 'Submitted'        
    --  ELSE        
    --   'Pending Action'        
    --  END         
    ,COUNT(vwp.SelectionID) OVER() TotalCount        
    from [dbo].[VW_UnderReview] vwp  WITH(NOLOCK)      
           
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON vwp.CandidateID = CM.CandidateID        
    LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwp.RequirementID         
    LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID         
        
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwp.JobTitleID        
            
    LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID = vwp.RequirementID        
    LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID        
    INNER JOIN ActionMaster AM WITH (NOLOCK) ON vwp.ActionID = AM.ActionID        
    LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID = vwp.RequirementID            
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = vwp.ActionTakenByUserID         
    LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID = CM.CandidateID        
LEFT JOIN Beta_vw_AddressDetail Ad WITH(NOLOCK) on Ad.AddressID = CCTX.AddressID         
    LEFT JOIN(        
     SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID         
      FROM IntensityDetailSelection WITH (NOLOCK)         
      GROUP BY SelectionID        
     ) AS Reviews ON Reviews.SelectionID = vwp.SelectionID        
    LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)         
     ON ins.IntensityDetailID=Reviews.IntensityDetailID        
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwp.RequirementID        
   WHERE  CAST(vwp.ActionTakenDate AS DATE ) BETWEEN @StartDate AND @EndDate        
     AND Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533             
    ORDER BY vwp.SelectionID ASC        
  END        
  ELSE        
   BEGIN        
   --Select 'adsadasdsadsa'        
    SELECT         
     vwp.RequirementID            
     ,vwp.ClientName        
     ,ISNULL(cct.ClientContactName,'--') as ClientContactName        
     ,ISNULL(cct.ContactNumber,'') as ContactNumber        
     ,vwp.RequirementCode        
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
     ,convert(varchar(12),vwp.ActionTakenDate,101)as ActionTakenDate        
     ,UM.DisplayUserName as SubmittedBy            
     ,SubmissionStatus='Pending for review'        
     ,ResumeStatus = 'Under Review'        
     --CASE WHEN ins.ResumeStatus=1 THEN 'Accept'        
     --  WHEN ins.ResumeStatus = 2 THEN 'Hold Off'        
     --  WHEN ins.ResumeStatus = 3 THEN 'Reject'        
     --  WHEN ins.ResumeStatus = 4 THEN 'Pending Action'        
     --  WHEN ins.ResumeStatus = 5 THEN 'Under Review'        
     --  WHEN ins.ResumeStatus = 6 THEN 'Ready For Submit'        
     --  WHEN ins.ResumeStatus = 7 THEN 'Submitted'        
     --  ELSE        
     --   'Pending Action'        
     --  END         
     ,COUNT(vwp.SelectionID) OVER() TotalCount        
    FROM [dbo].[VW_UnderReview] vwp        
           
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON vwp.CandidateID = CM.CandidateID        
    LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwp.RequirementID         
    LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID         
        
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwp.JobTitleID        
            
    LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID = vwp.RequirementID        
    LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID        
    INNER JOIN ActionMaster AM WITH (NOLOCK) ON vwp.ActionID = AM.ActionID        
    LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID = vwp.RequirementID            
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = vwp.ActionTakenByUserID         
    LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID = CM.CandidateID        
    LEFT JOIN Beta_vw_AddressDetail Ad WITH(NOLOCK) on Ad.AddressID = CCTX.AddressID         
    LEFT JOIN(        
     SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID         
      FROM IntensityDetailSelection WITH (NOLOCK)         
      GROUP BY SelectionID        
     ) AS Reviews ON Reviews.SelectionID = vwp.SelectionID        
    LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)         
     ON ins.IntensityDetailID=Reviews.IntensityDetailID        
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwp.RequirementID        
            
   WHERE  CAST(vwp.ActionTakenDate AS DATE ) BETWEEN @StartDate AND @EndDate        
     AND Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533       
                    
   ORDER BY vwp.SelectionID ASC        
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


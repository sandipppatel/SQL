CREATE PROCEDURE [Beta_Usp_SPBoard_ShortlistedList]   
/*  
 Author  : Nehal  
 Created On : 01/14/2022  
 Description : SPBoard Shortlisted details.............  
 Changed History ------------------------------------------------------------------------  
 SRNo. Date.    Modifier  Description                                                                                                                                                                
 1  07-June-2024    Srishti Gaur      Added a check for statusId CABID:10493   
 2  10-June-2024    Srishti Gaur      Added a check for statusId CABID:10533  
*/  
 @PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@StartDate DATETIME = NULL  
 ,@EndDate DATETIME = NULL  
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
     
   SELECT   
    vwsh.RequirementID  
    ,CMs.ClientName  
    ,ISNULL(cct.ClientContactName,'--') as ClientContactName  
    ,ISNULL(cct.ContactNumber,'') as ContactNumber  
    ,vwsh.RequirementCode  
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
    ,convert(varchar(12),vwsh.ActionTakenDate,101)as ActionTakenDate  
    ,UM.DisplayUserName  
    ,COUNT(vwsh.MultipleSelectionID) OVER() TotalCount  
   FROM [dbo].[VW_Shortlist] vwsh WITH(NOLOCK) 
    INNER JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = vwsh.MultipleSelectionID  
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = vwsh.SubmissionByUserID  
    INNER JOIN CandidateMaster CM WITH (NOLOCK) ON vwsh.CandidateID = CM.CandidateID  
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = vwsh.JobTitleID  
    INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = vwsh.ClientID  
    INNER JOIN ActionMaster AM WITH (NOLOCK) ON vwsh.ActionID = AM.ActionID  
  
    LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = vwsh.RequirementID   
    LEFT JOIN Beta_vw_AddressDetail REQAD on REQAD.AddressID = RL.AddressID   
    LEFT JOIN  RequirementVMSManager RVM WITH (NOLOCK) ON  Rvm.RequirementID = vwsh.RequirementID  
    LEFT JOIN  ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID  
    LEFT JOIN  RequirementUserTxn RUT WITH (NOLOCK) ON  RUT.RequirementID = vwsh.RequirementID      
      
    LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK)ON  CCTX.CandidateID = CM.CandidateID  
    LEFT JOIN Beta_vw_AddressDetail Ad WITH(NOLOCK) on Ad.AddressID = CCTX.AddressID   
      
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwsh.RequirementID  
   WHERE  CAST(vwsh.ActionTakenDate AS DATE)  BETWEEN @StartDate AND @EndDate  
   AND vwsh.Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533        
   ORDER BY vwsh.MultipleSelectionID asc  
  
  DROP TABLE #AllReqIDs  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO


CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_QualifyingStage]             
 /*            
 Author  : Nehal.            
 Created On : 06/09/2021            
 Description : Get Qualifying Stage Board...            
 Parameters :             
 Exec [Beta_Usp_SPBoard_QualifyingStage]             
  @StartDate = '05/29/2022',             
  @EndDate = '06/04/2022',            
  @udtAllREQparam udt_AllREQ_IDs READONLY            
            
 Changed History ------------------------------------------------------------------------            
 SRNo. Date.    Modifier  Description                                                                                                                                                                          
 1  06-06-2023   Sandip Patel.   Change the view instead of vw_prospetive            
 2  07-June-2024    Srishti Gaur      Added a check for statusId CABID:10493             
 3  10-June-2024    Srishti Gaur      Added a check for statusId CABID:10533            
 */            
 @StartDate DATETIME = NULL            
 ,@EndDate DATETIME = NULL            
 --,@LocationID INT = 1            
 ,@CompanyID INT = 0            
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY            
AS            
BEGIN            
 BEGIN TRY            
  SET NOCOUNT ON;            
             
           
              
  --CREATE TABLE #AllUsersByLocation(UserID INT);            
  --INSERT INTO #AllUsersByLocation SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE LocationID = @LocationID;            
              
  CREATE TABLE #AllReqIDs(RequirementID INT);            
  INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);            
            
  CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]            
    ON #AllReqIDs ([RequirementID]);            
            
  DECLARE @Calls INT            
   ,@EmailSent INT             
   ,@Prospective INT               
   ,@ReadyToSubmit INT            
   ,@Submission INT            
   ,@Shortlisted INT            
   ,@InterviewPending INT            
   ,@InterviewCompleted INT            
   ,@Interview INT            
              
  SELECT @Calls = COUNT(0)            
   FROM dbo.CandidateCallConversationTxn  CCT WITH (NOLOCK)            
   INNER JOIN CallConversation Cc WITH (NOLOCK) ON cc.CallConversationID = cct.CallConversationID          
   INNER JOIN CandidateMaster CM WITH (NOLOCK) ON cm.CandidateID = cct.CandidateID          
   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = cct.RequirementID          
   INNER JOIN UserMaster UM WITH (NOLOCK) on um.UserID=CCT.UserID            
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID=CCT.RequirementID            
   --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID            
  WHERE CCT.CompanyID=@CompanyID            
     AND CAST(CandidateCallConversationDate as date) BETWEEN  CAST(@StartDate as date) AND CAST(@EndDate as date)          
          
          
  SELECT @EmailSent =COUNT(temp.EmailToCandidateID)            
  FROM (            
    SELECT  ETC.EmailToCandidateID            
    FROM EmailToCandidate ETC WITH (NOLOCK)            
     LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=ETC.UserID            
     INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID=ETC.RequirementID            
     --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID            
    WHERE ETC.CompanyID=@CompanyID            
    -- AND EmailSentTypeID = 2            
     AND CAST(EmailSentDate as date) BETWEEN  CAST(@StartDate as date) AND CAST(@EndDate as date)          
   UNION            
    SELECT  ETC.EmailToCandidateID            
                FROM ArchiveDBData.Sourcepros.EmailToCandidate ETC WITH (NOLOCK)            
     LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=ETC.UserID            
     INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID=ETC.RequirementID            
     --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID            
                WHERE ETC.CompanyID=@CompanyID            
    -- AND EmailSentTypeID = 2            
     AND CAST(EmailSentDate as date) BETWEEN  CAST(@StartDate as date) AND CAST(@EndDate as date)          
   )as temp            
            
  SELECT @Prospective = COUNT(1)             
 FROM [dbo].[VW_UnderReview] vwp WITH(NOLOCK)           
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwp.RequirementID            
  WHERE CAST(vwp.ActionTakenDate AS DATE ) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)          
   AND vwp.Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533           
            
  --FROM [dbo].[VW_Prospective] vwp            
  --  INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID=vwp.RequirementID            
  --  --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID=vwp.ActionTakenByUserID            
  --WHERE CAST(vwp.ActionTakenDate AS DATE ) BETWEEN @StartDate AND @EndDate            
  -- AND Statusid not in (5,7,8,10,12,13)            
            
  IF Object_ID('tempdb..#TempSubmission')IS not null      
  BEGIN      
 DROP TABLE #TempSubmission;      
  END          
            
  CREATE Table #TempSubmission(RequirementID int, ActionTakenDate date, ActionTakenByUserID int, SubmissionStatus int, StatusID int, IntensityStatusID int )            
  INSERT INTO #TempSubmission            
   SELECT V.RequirementID, V.ActionTakenDate, V.ActionTakenByUserID, V.SubmissionStatus , V.StatusID, V.IntensityStatusID            
   FROM [dbo].[VW_Submission] V  WITH(NOLOCK)          
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = V.RequirementID            
    WHERE CAST(v.ActionTakenDate AS DATE ) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)        
      AND Statusid not in (5,7,8,10,12,13,14,15)      
        
        
  CREATE NONCLUSTERED INDEX [IX_VwTempSubmission_RequirementID]      
  ON #TempSubmission (RequirementID);      
      
      
      
  SELECT @ReadyToSubmit = COUNT(1)            
  FROM #TempSubmission tempSubmission               
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempSubmission.RequirementID            
   --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID = tempSubmission.ActionTakenByUserID            
  WHERE (tempSubmission.SubmissionStatus = 1 and IntensityStatusID  = 6)            
   AND CAST(tempSubmission.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)          
   AND Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533           
           
   SELECT @Submission=count(0)         
   FROM [dbo].[VW_Submission] V  WITH(NOLOCK)          
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = V.RequirementID           
    WHERE CAST(v.ActionTakenDate AS DATE ) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)        
      AND Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533      
	 and V.SubmissionStatus = 2
  

      
            
  SELECT @Shortlisted = count(1)            
  FROM [dbo].[VW_Shortlist] vwshl            
   INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwshl.RequirementID                 
   --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID = vwshl.ActionTakenByUserID            
  WHERE  CAST(vwshl.ActionTakenDate AS DATE)  BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)            
   AND Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533            
            
      
  IF Object_ID('tempdb..#TempInterview')IS not null      
  BEGIN      
 DROP TABLE #TempInterview;      
  END       
      
  CREATE Table #TempInterview(RequirementID int, ActionTakenDate date, InterviewTakenDate date, InterviewResultID int, ActionTakenByUserID int, StatusID  int)            
  INSERT INTO #TempInterview            
   SELECT v.RequirementID, ActionTakenDate, InterviewTakenDate, InterviewResultID, ActionTakenByUserID, StatusID            
   FROM [dbo].[VW_Interview] v WITH(NOLOCK)       
 INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = v.RequirementID                 
 WHERE  CAST(v.ActionTakenDate AS DATE)  BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)          
          AND Statusid not in (5,7,8,10,12,13,14,15)       
            
          
       
  CREATE NONCLUSTERED INDEX [IX_TempInterview_RequirementID_12312313123]      
  ON #TempInterview ([InterviewResultID],[InterviewTakenDate],[StatusID])      
  INCLUDE (RequirementID);        
            
  SELECT @Interview = COUNT(1)            
  FROM #TempInterview tempInterview            
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempInterview.RequirementID                 
    --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID = tempInterview.ActionTakenByUserID            
  WHERE (CAST(tempInterview.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE))             
     --OR -- commented by Nehal - 09/17/2022            
     --CAST(tempInterview.InterviewTakenDate as DATE) BETWEEN @StartDate AND @EndDate) -- commented by Nehal - 09/17/2022            
     AND Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533           
            
  SELECT @InterviewPending = COUNT(1)            
   FROM [dbo].[VW_Interview] tempInterview            
    INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempInterview.RequirementID                 
    --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID = tempInterview.ActionTakenByUserID            
  WHERE tempInterview.InterviewResultID = 1 ----- Pending            
 AND CAST(tempInterview.InterviewTakenDate as DATE) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)           
   AND Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533           
            
            
  SELECT @InterviewCompleted = COUNT(1)            
  FROM [dbo].[VW_Interview] tempInterview          
  INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempInterview.RequirementID                 
    --INNER JOIN #AllUsersByLocation UL WITH(NOLOCK) ON UL.UserID = tempInterview.ActionTakenByUserID            
  WHERE tempInterview.InterviewResultID = 3 ----- Completed            
   AND CAST(tempInterview.InterviewTakenDate as DATE) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate  as DATE)           
   AND Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533            
              
  SELECT @Calls As 'Calls'            
   ,@EmailSent As 'EmailSent'            
   ,@Prospective As 'Prospective'            
   ,@ReadyToSubmit As 'ReadyToSubmit'            
   ,@Submission As 'Submission'            
   ,@Shortlisted As 'Shortlisted'            
   ,@Interview As 'Interview'            
   ,@InterviewPending As 'InterviewPending'            
   ,@InterviewCompleted As 'InterviewCompleted'            
               
            
  DROP TABLE #AllReqIDs;            
  --DROP TABLE #AllUsersByLocation;            
  DROP TABLE #TempSubmission            
  DROP TABLE #TempInterview            
            
 SET NOCOUNT OFF            
 END TRY            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO


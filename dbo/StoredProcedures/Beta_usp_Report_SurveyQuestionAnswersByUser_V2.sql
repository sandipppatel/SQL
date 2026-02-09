 
CREATE PROCEDURE[dbo].[Beta_usp_Report_SurveyQuestionAnswersByUser_V2]  
 -- =============================================  
 -- Author  : Ravisha Joshi  
 -- Create date : 25 Jan 2024  
 -- Description : Get user wise survey summary of candidate completed survey.   
 -- Parameters : Exec [Beta_usp_Report_SurveyQuestionAnswersByUser_V2] 2424,1,'2024-01-01','2024-07-30',1
 --Change History 
--1.  Sunil Jadhav       19-Sept-2025           Added 30,60,90 Days Survey into Survey.RangamCaresSurveyAfterOrientation
 -- =============================================  
@UserID  INT  = 0  
,@Flag  INT  = 0  
,@StartDate DATETIME = NULL  
,@EndDate   DATETIME = NULL  
,@CompanyID TINYINT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  Declare  @ActionTaken INT= 0, @AccountManager varchar(50) = '',
  @SurveyMasterID VARCHAR(250) =NULL ;  
    
  IF (@Startdate = '' OR @StartDate IS NULL)  
  BEGIN  
   SET @StartDate = GETDATE();  
  END  
  IF (@EndDate = '' OR @EndDate IS NULL)  
  BEGIN  
   SET @EndDate = GETDATE();  
  END  
  
   IF @flag = 1  
                 BEGIN  
                     SET @ActionTaken = 3;  
      SELECT @SurveyMasterID = KeyValue FROM AppConfig with(nolock) WHERE KeyText = 'Survey.Submission' AND CompanyID = 1  
                 END;  
             ELSE  
             IF @flag = 2  
                 BEGIN  
                     SET @ActionTaken = 5;  
      SELECT @SurveyMasterID = KeyValue FROM AppConfig with(nolock) WHERE KeyText = 'Survey.Interview' AND CompanyID = 1  
                 END;  
             ELSE  
             IF @flag = 3  
                 BEGIN  
                     SET @ActionTaken = 7;  
      SELECT @SurveyMasterID = KeyValue FROM AppConfig with(nolock) WHERE KeyText = 'Survey.OfferAccepted' AND CompanyID = 1  
                 END;  
     
   ELSE  
    IF @flag = 4  
                 BEGIN  
                     SET @ActionTaken = 15;  
      SELECT @SurveyMasterID = KeyValue FROM AppConfig WHERE KeyText = 'Survey.RangamCaresSurveyAfterOrientation' AND CompanyID = 1  
                 END;  
   ELSE  
    IF @flag = 6  
                 BEGIN      
                     SET @ActionTaken = 18;  
      SELECT @SurveyMasterID = KeyValue FROM AppConfig with(nolock) WHERE KeyText = 'Survey.CandidateSurvey' AND CompanyID = 1  
                 END;  
             ELSE  
                 BEGIN  
                     SET @ActionTaken = 0;  
                     SET @SurveyMasterID = NULL;  
                 END;  
    
  IF @flag = 1  
   BEGIN  
                SELECT  DISTINCT SQM.SurveyQuestionMasterID,UM.UserID,   
     UM.DisplayUserName,   
     SQM.QuestionText AS SurveyQuestion,   
     CASE WHEN SAM.AnswerText LIKE '%No%'  THEN 'No' ELSE 'Yes' END AS SurveyAnswer,  
     SAM.CreatedBy,  
     SurveyAction = (SELECT ActionName FROM ActionMaster with(nolock) WHERE ActionID = @ActionTaken),  
     sr.StartDateUtc AS SurveyDate,  
     CM.CandidateID,  
     RM.RequirementID,  
     RM.RequirementCode,  
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName  
            
    FROM  dbo.SurveyResponse AS  SR WITH(NOLOCK)   
    INNER JOIN dbo.SurveyResponseTxn AS srt WITH(NOLOCK)   
     ON srt.SurveyResponseId = sr.SurveyResponseId   
    INNER JOIN dbo.CandidateSurveyTxn AS cst WITH(NOLOCK)   
     ON cst.SurveyResponseId = sr.SurveyResponseId   
    INNER JOIN dbo.CandidateSurveyCaseMasterTxn AS cscmt WITH(NOLOCK)   
     ON cscmt.CandidateSurveyTxnID = cst.CandidateSurveyTxnID   
    INNER JOIN dbo.UserMaster AS um WITH(NOLOCK)   
     ON cscmt.UserID = UM.UserID   
    INNER JOIN dbo.SurveyQuestionMaster AS SQM WITH(NOLOCK)  
     ON srt.SurveyQuestionMasterId = SQM.SurveyQuestionMasterId   
    INNER JOIN dbo.SurveyAnswerMaster AS SAM WITH(NOLOCK)   
     ON SAM.SurveyAnswerMasterId = srt.SurveyAnswerMasterId   
      AND SQM.SurveyQuestionMasterId = SAM.SurveyQuestionMasterId  
    --INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK)   
    -- ON SQA.SurveyQuestionID = SQ.SurveyQuestionID  
    --INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK)   
    -- ON AM.ActionID = SQA.ActionID   
    INNER JOIN SurveySelectionTxn sst WITH(NOLOCK)  
     ON sst.SurveyResponseId = sr.SurveyResponseId  
    INNER JOIN Selection AS S WITH(NOLOCK)   
     ON S.CandidateID = sr.MemberId AND sst.SelectionId = s.SelectionID  
    INNER JOIN MultipleSelection MS WITH(NOLOCK)   
     ON MS.SelectionID = S.SelectionID  
    INNER JOIN RequirementMaster AS RM WITH(NOLOCK)   
     ON RM.RequirementID = S.RequirementID  
    INNER JOIN CandidateMaster AS CM WITH(NOLOCK)   
     ON CM.CandidateID = sr.MemberId  
    WHERE S.CompanyID=@CompanyID   
     AND cscmt.UserID = @UserID  
     --AND SQA.ActionID = 3   
     AND MS.ActionTaken = @ActionTaken  
     --AND CAST(sr.StartDateUtc as DATE) = CAST(MS.ActionTakenDate as DATE)  
     AND CAST( sr.StartDateUtc AS DATE)   
     BETWEEN  CAST(ISNULL(@StartDate, sr.StartDateUtc) AS DATE)  
      AND CAST(ISNULL(@EndDate, sr.StartDateUtc) AS DATE)  
     AND  sr.SurveyMasterID IN (SELECT value FROM STRING_SPLIT(@SurveyMasterID, ','))
     AND CSCMT.UserID is not null  
   END;  
        ELSE IF @flag = 2  
             BEGIN  
    SELECT  DISTINCT SQM.SurveyQuestionMasterID,UM.UserID,   
     UM.DisplayUserName,   
     SQM.QuestionText AS SurveyQuestion,   
     CASE WHEN SAM.AnswerText LIKE '%No%'  THEN 'No' ELSE 'Yes' END AS SurveyAnswer,  
     SAM.CreatedBy,  
     SurveyAction = (SELECT ActionName FROM ActionMaster with(nolock) WHERE ActionID = @ActionTaken),  
     SR.StartDateUtc AS SurveyDate,  
     CM.CandidateID,  
     RM.RequirementID,  
     RM.RequirementCode,  
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName,  
     UAM.DisplayUserName as AccountManager  
    FROM  dbo.SurveyResponse AS  SR WITH(NOLOCK)   
    INNER JOIN dbo.SurveyResponseTxn AS srt WITH(NOLOCK)   
     ON srt.SurveyResponseId = sr.SurveyResponseId   
    INNER JOIN dbo.CandidateSurveyTxn AS cst WITH(NOLOCK)   
     ON cst.SurveyResponseId = sr.SurveyResponseId   
    INNER JOIN dbo.CandidateSurveyCaseMasterTxn AS cscmt WITH(NOLOCK)   
     ON cscmt.CandidateSurveyTxnID = cst.CandidateSurveyTxnID   
    INNER JOIN dbo.UserMaster AS um WITH(NOLOCK)   
     ON cscmt.UserID = UM.UserID   
    INNER JOIN dbo.SurveyQuestionMaster AS SQM WITH(NOLOCK)  
     ON srt.SurveyQuestionMasterId = SQM.SurveyQuestionMasterId   
    INNER JOIN dbo.SurveyAnswerMaster AS SAM WITH(NOLOCK)   
     ON SAM.SurveyAnswerMasterId = srt.SurveyAnswerMasterId   
      AND SQM.SurveyQuestionMasterId = SAM.SurveyQuestionMasterId  
    --INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK)   
    -- ON SQA.SurveyQuestionID = SQ.SurveyQuestionID  
    --INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK)   
    -- ON AM.ActionID = SQA.ActionID   
    INNER JOIN SurveySelectionTxn sst WITH(NOLOCK)  
     ON sst.SurveyResponseId = sr.SurveyResponseId  
    INNER JOIN Selection AS S WITH(NOLOCK)   
     ON S.CandidateID = sr.MemberId AND sst.SelectionId = s.SelectionID  
    INNER JOIN MultipleSelection MS WITH(NOLOCK)   
     ON MS.SelectionID = S.SelectionID  
    INNER JOIN RequirementMaster AS RM WITH(NOLOCK)   
     ON RM.RequirementID = S.RequirementID  
    INNER JOIN CandidateMaster AS CM WITH(NOLOCK)   
     ON CM.CandidateID = sr.MemberId       
    INNER JOIN RequirementUserTxn AS RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID  
    INNER JOIN UserMaster AS UAM WITH(NOLOCK) ON UAM.UserID = RUT.AccountManager  
    WHERE  S.CompanyID=@CompanyID   
     AND cscmt.UserID = @UserID  
     AND MS.ActionTaken = @ActionTaken  
     --AND CAST(sr.StartDateUtc as DATE) = CAST(MS.ActionTakenDate as DATE)  
     AND CAST( sr.StartDateUtc AS DATE)   
     BETWEEN  CAST(ISNULL(@StartDate, sr.StartDateUtc) AS DATE)  
      AND CAST(ISNULL(@EndDate, sr.StartDateUtc) AS DATE)  
     AND  sr.SurveyMasterID IN (SELECT value FROM STRING_SPLIT(@SurveyMasterID, ',')) 
     AND CSCMT.UserID is not null  
  
             END;  
        ELSE IF @flag = 3  
             BEGIN  
  SELECT  DISTINCT SQM.SurveyQuestionMasterId,UM.UserID,   
     UM.DisplayUserName,   
     SQM.QuestionText AS SurveyQuestion,   
     CASE WHEN SAM.AnswerText LIKE '%No%'     THEN 'No' ELSE 'Yes' END AS SurveyAnswer,  
     SAM.CreatedBy,  
     SurveyAction =  (SELECT ActionName FROM ActionMaster with(nolock) WHERE ActionID = @ActionTaken),  
     SR.StartDateUtc AS SurveyDate,  
     CM.CandidateID,  
     RM.RequirementID,  
     RM.RequirementCode,  
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName  
         
    FROM  dbo.SurveyResponse AS  SR WITH(NOLOCK)   
    INNER JOIN dbo.SurveyResponseTxn AS srt WITH(NOLOCK)   
     ON srt.SurveyResponseId = sr.SurveyResponseId   
    INNER JOIN dbo.CandidateSurveyTxn AS cst WITH(NOLOCK)   
     ON cst.SurveyResponseId = sr.SurveyResponseId   
    INNER JOIN dbo.CandidateSurveyCaseMasterTxn AS cscmt WITH(NOLOCK)   
     ON cscmt.CandidateSurveyTxnID = cst.CandidateSurveyTxnID   
    INNER JOIN dbo.UserMaster AS um WITH(NOLOCK)   
     ON cscmt.UserID = UM.UserID   
    INNER JOIN dbo.SurveyQuestionMaster AS SQM WITH(NOLOCK)  
     ON srt.SurveyQuestionMasterId = SQM.SurveyQuestionMasterId   
    INNER JOIN dbo.SurveyAnswerMaster AS SAM WITH(NOLOCK)   
     ON SAM.SurveyAnswerMasterId = srt.SurveyAnswerMasterId   
      AND SQM.SurveyQuestionMasterId = SAM.SurveyQuestionMasterId  
    --INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK)   
    -- ON SQA.SurveyQuestionID = SQ.SurveyQuestionID  
    --INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK)   
    -- ON AM.ActionID = SQA.ActionID   
    INNER JOIN SurveySelectionTxn sst WITH(NOLOCK)  
     ON sst.SurveyResponseId = sr.SurveyResponseId  
    INNER JOIN Selection AS S WITH(NOLOCK)   
     ON S.CandidateID = sr.MemberId AND sst.SelectionId = s.SelectionID  
    INNER JOIN MultipleSelection MS WITH(NOLOCK)   
     ON MS.SelectionID = S.SelectionID  
    INNER JOIN RequirementMaster AS RM WITH(NOLOCK)   
     ON RM.RequirementID = S.RequirementID  
    INNER JOIN CandidateMaster AS CM WITH(NOLOCK)   
     ON CM.CandidateID = sr.MemberId       
    INNER JOIN RequirementUserTxn AS RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID  
    INNER JOIN UserMaster AS UAM WITH(NOLOCK) ON UAM.UserID = RUT.AccountManager  
    WHERE  S.CompanyID=@CompanyID   
     AND cscmt.UserID = @UserID  
     AND MS.ActionTaken = @ActionTaken  
    -- AND CAST(sr.StartDateUtc as DATE) = CAST(MS.ActionTakenDate as DATE)  
     AND CAST( sr.StartDateUtc AS DATE)   
     BETWEEN  CAST(ISNULL(@StartDate, sr.StartDateUtc) AS DATE)  
      AND CAST(ISNULL(@EndDate, sr.StartDateUtc) AS DATE)  
     AND  sr.SurveyMasterID IN (SELECT value FROM STRING_SPLIT(@SurveyMasterID, ','))  
     AND CSCMT.UserID is not null  
  
                 END;  
     
      ELSE IF @flag = 4  
             BEGIN  
                SELECT  DISTINCT SQM.SurveyQuestionMasterID,  
     UserID=ISNULL(UM.UserID,RangamCaresUser.UserID),  
                             DisplayUserName=ISNULL(UM.DisplayUserName,RangamCaresUser.DisplayUserName),   
     SQM.QuestionText AS SurveyQuestion,   
     CASE WHEN (SAm.AnswerText LIKE '%No%' OR SAM.AnswerText LIKE 'NO') THEN 'No' ELSE 'Yes' END AS SurveyAnswer,  
     SAM.CreatedBy,  
     'RangamCaresAfterOrientation Survey' AS SurveyAction,  
     SR.StartDateUtc AS SurveyDate,  
     CM.CandidateID,  
     RM.RequirementID,  
     RM.RequirementCode,  
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName,  
     SR.SurveyResponseID --CandidateRepliedWithID  
         
    FROM dbo.SurveyResponse AS  SR WITH(NOLOCK)   
    INNER JOIN dbo.SurveyResponseTxn AS srt WITH(NOLOCK)   
     ON srt.SurveyResponseId = sr.SurveyResponseId   
    LEFT JOIN dbo.CandidateSurveyTxn AS cst WITH(NOLOCK)   
     ON cst.SurveyResponseId = sr.SurveyResponseId   
    LEFT JOIN dbo.CandidateSurveyCaseMasterTxn AS cscmt WITH(NOLOCK)   
     ON cscmt.CandidateSurveyTxnID = cst.CandidateSurveyTxnID   
    --INNER JOIN dbo.UserMaster AS um WITH(NOLOCK)   
    -- ON cscmt.UserID = UM.UserID   
    INNER JOIN dbo.SurveyQuestionMaster AS SQM WITH(NOLOCK)  
     ON srt.SurveyQuestionMasterId = SQM.SurveyQuestionMasterId   
    INNER JOIN dbo.SurveyAnswerMaster AS SAM WITH(NOLOCK)   
     ON SAM.SurveyAnswerMasterId = srt.SurveyAnswerMasterId   
      AND SQM.SurveyQuestionMasterId = SAM.SurveyQuestionMasterId  
    --INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK)   
    -- ON SQA.SurveyQuestionID = SQ.SurveyQuestionID  
    --INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK)   
    -- ON AM.ActionID = SQA.ActionID   
    left JOIN SurveySelectionTxn sst WITH(NOLOCK)  
     ON sst.SurveyResponseId = sr.SurveyResponseId  
    INNER JOIN Selection AS S WITH(NOLOCK)   
     ON S.CandidateID = sr.MemberId AND sst.SelectionId = s.SelectionID  
    INNER JOIN MultipleSelection MS WITH(NOLOCK)   
     ON MS.SelectionID = S.SelectionID  
    INNER JOIN RequirementMaster AS RM WITH(NOLOCK)   
     ON RM.RequirementID = S.RequirementID  
    INNER JOIN CandidateMaster AS CM WITH(NOLOCK)   
     ON CM.CandidateID = sr.MemberId       
    INNER JOIN RequirementUserTxn AS RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID  
    INNER JOIN UserMaster AS UAM WITH(NOLOCK) ON UAM.UserID = RUT.AccountManager      
    INNER JOIN OfferAcceptedTXN AS OATxn WITH(NOLOCK) ON MS.MultipleSelectionID = OATxn.MultipleSelectionID  
    INNER JOIN EmploymentOfferAcceptedTXN AS EOATxn WITH(NOLOCK) ON OATxn.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
    INNER JOIN Employment AS E WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = E.EmploymentOATXNID  
    Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID  
       Left JOIN UserMaster RangamCaresUser WITH (NOLOCK) ON CH.RangamCareID= RangamCaresUser.UserID  
         LEFT JOIN RCCaseMaster RCC WITH(NOLOCK) ON cscmt.CaseMasterID=RCC.CaseMasterID  
        LEFT JOIN dbo.UserMaster AS um WITH (NOLOCK) ON cscmt.UserID = UM.UserID--RCC.RCTeamMemberID = UM.UserID  
      
    WHERE  S.CompanyID=@CompanyID   
     AND (UM.UserID = @UserID OR RangamCaresUser.UserID=@UserID)  
     --AND cscmt.UserID = @UserID     
     AND CAST( sr.StartDateUtc AS DATE)   
     BETWEEN  CAST(ISNULL(@StartDate, sr.StartDateUtc) AS DATE)  
      AND CAST(ISNULL(@EndDate, sr.StartDateUtc) AS DATE)  
     AND  sr.SurveyMasterID IN (SELECT value FROM STRING_SPLIT(@SurveyMasterID, ','))  
     --AND CSCMT.UserID is not null  
     --order by SurveyQuestionMasterID ASC  
  
                 END;  
  
     ELSE IF @flag = 6  
             BEGIN  
                SELECT  DISTINCT SQM.SurveyQuestionMasterID,  
     UserID=ISNULL(UM.UserID,RangamCaresUser.UserID),  
                             DisplayUserName=ISNULL(UM.DisplayUserName,RangamCaresUser.DisplayUserName),   
     SQM.QuestionText AS SurveyQuestion,   
     --CASE WHEN (SOA.OfferedAnswerText LIKE '%No%' OR SOA.OfferedAnswerText LIKE 'NO') THEN 'No' ELSE 'Yes' END AS SurveyAnswer,  
     ISNULL(SAM.AnswerText,SRT.OtherResponse) AS SurveyAnswer,  
     SAM.CreatedBy,  
     'Candidate Survey' AS SurveyAction,  
     sr.StartDateUtc AS SurveyDate,  
     CM.CandidateID,  
     RM.RequirementID,  
     RM.RequirementCode,  
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName,  
     SR.SurveyResponseId --CandidateRepliedWithID  
         
    FROM dbo.SurveyResponse AS  SR WITH(NOLOCK)   
    INNER JOIN dbo.SurveyResponseTxn AS srt WITH(NOLOCK)   
     ON srt.SurveyResponseId = sr.SurveyResponseId   
    INNER JOIN dbo.CandidateSurveyTxn AS cst WITH(NOLOCK)   
     ON cst.SurveyResponseId = sr.SurveyResponseId   
    INNER JOIN dbo.CandidateSurveyCaseMasterTxn AS cscmt WITH(NOLOCK)   
     ON cscmt.CandidateSurveyTxnID = cst.CandidateSurveyTxnID   
    INNER JOIN dbo.SurveyQuestionMaster AS SQM WITH(NOLOCK)  
     ON srt.SurveyQuestionMasterId = SQM.SurveyQuestionMasterId   
    INNER JOIN dbo.SurveyAnswerMaster AS SAM WITH(NOLOCK)   
     ON SAM.SurveyAnswerMasterId = srt.SurveyAnswerMasterId   
      AND SQM.SurveyQuestionMasterId = SAM.SurveyQuestionMasterId  
    --INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK)   
    -- ON SQA.SurveyQuestionID = SQ.SurveyQuestionID  
    --INNER JOIN DBO.ActionMaster AS AM WITH(NOLOCK)   
    -- ON AM.ActionID = SQA.ActionID   
    INNER JOIN SurveySelectionTxn sst WITH(NOLOCK)  
     ON sst.SurveyResponseId = sr.SurveyResponseId  
    INNER JOIN Selection AS S WITH(NOLOCK)   
     ON S.CandidateID = sr.MemberId AND sst.SelectionId = s.SelectionID  
    INNER JOIN MultipleSelection MS WITH(NOLOCK)   
     ON MS.SelectionID = S.SelectionID  
    INNER JOIN RequirementMaster AS RM WITH(NOLOCK)   
     ON RM.RequirementID = S.RequirementID  
    INNER JOIN CandidateMaster AS CM WITH(NOLOCK)   
     ON CM.CandidateID = sr.MemberId  
    INNER JOIN OfferAcceptedTXN AS OATxn WITH(NOLOCK) ON MS.MultipleSelectionID = OATxn.MultipleSelectionID  
    INNER JOIN EmploymentOfferAcceptedTXN AS EOATxn WITH(NOLOCK) ON OATxn.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
    INNER JOIN Employment AS E WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = E.EmploymentOATXNID  
    Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID  
       Left JOIN UserMaster RangamCaresUser WITH (NOLOCK) ON CH.RangamCareID= RangamCaresUser.UserID  
         LEFT JOIN RCCaseMaster RCC WITH(NOLOCK) ON cscmt.CaseMasterID=RCC.CaseMasterID  
        LEFT JOIN dbo.UserMaster AS um WITH (NOLOCK) ON um.UserID = cscmt.UserID --RCC.RCTeamMemberID = UM.UserID      
     
    WHERE S.CompanyID=@CompanyID   
     AND (CM.CandidateID = @UserID )  
     --AND SQA.ActionID = 3   
     AND MS.ActionTaken = @ActionTaken  
     --AND CAST(sr.StartDateUtc as DATE) = CAST(MS.ActionTakenDate as DATE)  
     AND CAST( sr.StartDateUtc AS DATE)   
     BETWEEN  CAST(ISNULL(@StartDate, sr.StartDateUtc) AS DATE)  
      AND CAST(ISNULL(@EndDate, sr.StartDateUtc) AS DATE)  
     AND  sr.SurveyMasterID IN (SELECT value FROM STRING_SPLIT(@SurveyMasterID, ',')) 
     -- AND SQA.ActionID = 18  
      ORDER BY SQM.SurveyQuestionMasterID ASC  
                 END;  
       
     
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END;

GO


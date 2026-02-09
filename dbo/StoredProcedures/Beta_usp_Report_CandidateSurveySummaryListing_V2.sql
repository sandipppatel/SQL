

CREATE PROCEDURE [dbo].[Beta_usp_Report_CandidateSurveySummaryListing_V2]      
-- =============================================      
-- Author  : Ravisha Joshi      
-- Create date : 22-01-2024      
-- Description : Get summary of candidate completed survey.       
-- Parameters : Exec [Beta_usp_Report_CandidateSurveySummaryListing_V2]  1,20,NULL,'05/08/2025','05/08/2025',0,1081,14,NULL      
--Change History     
--1.  Sunil Jadhav       19-Sept-2025           Added 30,60,90 Days Survey into Survey.RangamCaresSurveyAfterOrientation    
--2   Sunil Jadhav       08 Dec 2025            Replcaed CSCMT.userID to RangamCareUser.userID for @RangamCaresRepID condition and few tables after Selection table to ClientHolding Table
--3   Sunil Jadhav       30 Dec 2025            @RangamCarescount issue  
--- =============================================      
----DECLARE        
@PageNo    INT= 1,        
@PageSize  INT= 100,        
@UserID    INT= 0,        
@StartDate DATETIME = NULL,        
@EndDate   DATETIME = NULL,        
@Flag      INT= 0,        
@LoginID INT = 0        
,@CompanyID TINYINT=1        
,@RangamCaresRepID INT=0         
AS      
     BEGIN      
         BEGIN TRY      
             SET NOCOUNT ON;      
      

   DECLARE @SurveyMasterID VARCHAR(250) = NULL;      
    DECLARE @LoggedInRole INT=0      
             DECLARE @firstRecord INT,     
    @ActionTaken INT= 0;                   
              
    IF(@StartDate IS NULL      
                OR @StartDate = '')      
                 BEGIN      
                     SET @StartDate = CAST('1753-1-1' AS DATETIME);      
                 END;      
             IF(@EndDate IS NULL      
                OR @EndDate = '')      
                 BEGIN      
                     SET @EndDate = GETDATE();      
                 END;      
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
      SELECT @SurveyMasterID = KeyValue FROM AppConfig with(nolock) WHERE KeyText = 'Survey.RangamCaresSurveyAfterOrientation' AND CompanyID = 1      
                 END;      
         
             ELSE      
                 BEGIN      
                     SET @ActionTaken = 0;      
                     SET @SurveyMasterID = NULL;      
                 END;      
      
     DECLARE @TempUserList TABLE(uSERiD INT)      
           
          
    IF OBJECT_ID('TEMPDB..#T')IS NOT NULL      
    BEGIN      
      DROP TABLE #T      
    END       
    IF OBJECT_ID('TEMPDB..#tblUserID')IS NOT NULL      
    BEGIN      
      DROP TABLE #tblUserID      
    END      
      
    CREATE TABLE #tblUserID(UserID INT,RoleID INT)      
  SELECT TOP 1 @LoggedInRole=RoleID FROM UserRoles WITH(NOLOCK) WHERE RoleID in(1,5,6,17)      
   AND UserID=@LoginID         
         
  IF(@UserID=0 OR @UserID IS NULL)      
    BEGIN      
     WITH UserReporting AS (      
      SELECT ReportAuthorityID, UserID, ParentUserID      
      FROM UserReportAuthority WITH (NOLOCK)       
       WHERE ParentUserID = @UserID -- this condition defines the ultimate ancestors in your chain, change it as appropriate      
      UNION ALL      
       SELECT m.ReportAuthorityID, m.UserID, m.ParentUserID      
       FROM UserReportAuthority m WITH (NOLOCK)       
       JOIN UserReporting  ON m.ParentUserID = UserReporting.UserID      
      )      
      INSERT INTO #tblUserID      
      Select UserID,RoleID FROM      
      (SELECT UR.UserID,um.RoleID      
       FROM UserReporting UR WITH (NOLOCK)       
       inner join UserMaster UM with(nolock) ON um.UserID=UR.UserID      
      UNION       
       select @LoginID,@LoggedInRole)m      
    END      
   ELSE IF @LoggedInRole NOT IN(1,5,6,17)      
    BEGIN      
     INSERT INTO #tblUserID      
     SELECT um.UserID,um.RoleID      
      FROM UserMaster UM WITH (NOLOCK) WHERE um.UserID=@UserID   
    END      
      
      
      
        
      
---------------For Count On Tab------------------------------------      
      
Select       
  'SubmissionCount' =  (Select distinct Count(1) OVER()      
       From SurveyResponse SR WITH(NOLOCK)       
       INNER JOIN SurveyMaster sm WITH(NOLOCK)      
        ON sm.SurveyMasterId = sr.SurveyMasterID      
        LEFT JOIN CandidateSurveyTxn CST WITH(NOLOCK)       
            ON SR.SurveyResponseID = CST.SurveyResponseID      
        LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT WITH(NOLOCK)      
          ON CSCMT.CandidateSurveyTxnID = CST.CandidateSurveyTxnID      
        LEFT JOIN AppConfig AC WITH(NOLOCK)      
          ON AC.KeyValue = SM.SurveyMasterId      
        INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)       
            ON  SST.SurveyResponseId = SR.SurveyResponseId      
        INNER JOIN Selection S WITH(NOLOCK)       
            ON  S.SelectionID = SST.SelectionID      
       Where S.CompanyID=@CompanyID AND  AC.KeyTEXT = 'Survey.Submission'             
        AND ((@LoggedInRole NOT IN(1,5,6,17) AND CSCMT.UserID IN( SELECT UserID FROM #tblUserID))      
         or(@LoggedInRole  IN(1,5,6,17) AND 1=1))      
       --  AND ((@UserID > 0 AND CSCMT.UserID = @UserID) OR ((@UserID is null or @UserID <= 0) AND 1=1 ))      
         AND CSCMT.UserID = CASE       
           WHEN @UserID > 0      
            THEN @UserID      
           ELSE CSCMT.UserID      
           END       
      
       AND CAST( SR.StartDateUtc AS DATE)       
         BETWEEN  CAST(ISNULL(@StartDate, SR.StartDateUtc) AS DATE)      
           AND CAST(ISNULL(@EndDate,SR.StartDateUtc) AS DATE)      
       AND CSCMT.UserID IS NOT NULL       
       Group By  sr.SurveyResponseId,UserID,sr.MemberId), --  S.RequirementID),      
  'InterviewCount' =  (Select distinct Count(1) OVER()       
       From SurveyResponse SR WITH(NOLOCK)       
       INNER JOIN SurveyMaster sm WITH(NOLOCK)      
        ON sm.SurveyMasterId = sr.SurveyMasterID      
        LEFT JOIN CandidateSurveyTxn CST WITH(NOLOCK)       
            ON SR.SurveyResponseID = CST.SurveyResponseID      
        LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT WITH(NOLOCK)      
          ON CSCMT.CandidateSurveyTxnID = CST.CandidateSurveyTxnID      
        LEFT JOIN AppConfig AC WITH(NOLOCK)      
          ON AC.KeyValue = SM.SurveyMasterId      
        INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)       
            ON  SST.SurveyResponseId = SR.SurveyResponseId      
        INNER JOIN Selection S WITH(NOLOCK)       
            ON  S.SelectionID = SST.SelectionID      
       Where S.CompanyID=@CompanyID     
   AND AC.KeyTEXT = 'Survey.Interview'        
   AND ((@LoggedInRole NOT IN(1,5,6,17)     
   AND CSCMT.UserID IN( SELECT UserID FROM #tblUserID))      
    or(@LoggedInRole  IN(1,5,6,17) AND 1=1))      
       
   AND CSCMT.UserID = CASE       
           WHEN @UserID > 0      
            THEN @UserID      
           ELSE CSCMT.UserID      
           END       
  AND CAST( sr.StartDateUtc AS DATE)       
   BETWEEN  CAST(ISNULL(@StartDate, sr.StartDateUtc) AS DATE)      
   AND CAST(ISNULL(@EndDate, sr.StartDateUtc) AS DATE)      
  AND CSCMT.UserID IS NOT NULL       
  Group By  sr.SurveyResponseId,UserID,sr.MemberId),-- S.RequirementID),      
    
  'HiredCount' =  (Select distinct Count(1) OVER()       
       From  SurveyResponse SR WITH(NOLOCK)       
       INNER JOIN SurveyMaster sm WITH(NOLOCK)      
        ON sm.SurveyMasterId = sr.SurveyMasterID      
        LEFT JOIN CandidateSurveyTxn CST WITH(NOLOCK)       
            ON SR.SurveyResponseID = CST.SurveyResponseID      
        LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT WITH(NOLOCK)      
          ON CSCMT.CandidateSurveyTxnID = CST.CandidateSurveyTxnID      
        LEFT JOIN AppConfig AC WITH(NOLOCK)      
          ON AC.KeyValue = SM.SurveyMasterId      
        INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)       
            ON  SST.SurveyResponseId = SR.SurveyResponseId      
        INNER JOIN Selection S WITH(NOLOCK)       
            ON  S.SelectionID = SST.SelectionID      
       Where S.CompanyID=@CompanyID  AND  AC.KeyTEXT = 'Survey.OfferAccepted'             
        AND ((@LoggedInRole NOT IN(1,5,6,17) AND CSCMT.UserID IN( SELECT UserID FROM #tblUserID))      
         or(@LoggedInRole  IN(1,5,6,17) AND 1=1))      
        -- AND ((@UserID > 0 AND CSCMT.UserID = @UserID) OR ((@UserID is null or @UserID <= 0) AND 1=1 ))      
         AND CSCMT.UserID = CASE       
           WHEN @UserID > 0      
            THEN @UserID      
           ELSE CSCMT.UserID      
           END       
       AND CAST( SR.StartDateUtc AS DATE)       
         BETWEEN  CAST(ISNULL(@StartDate, SR.StartDateUtc) AS DATE)      
           AND CAST(ISNULL(@EndDate,SR.StartDateUtc) AS DATE)      
       AND CSCMT.UserID IS NOT NULL       
       Group By sr.SurveyResponseId,UserID,sr.MemberId), -- S.RequirementID)     
        
   'RangamCaresCount'=(
    SELECT DISTINCT
           COUNT(1) OVER () AS RangamCaresCount
    FROM
    ((Select distinct sr.MemberId   
       From SurveyResponse SR WITH(NOLOCK)       
       INNER JOIN SurveyMaster sm WITH(NOLOCK)      
        ON sm.SurveyMasterId = sr.SurveyMasterID      
        LEFT JOIN CandidateSurveyTxn CST WITH(NOLOCK)       
            ON SR.SurveyResponseID = CST.SurveyResponseID              
        LEFT JOIN ( SELECT s.value AS KeyValue, AC.KeyText    
                         FROM AppConfig AC WITH (NOLOCK)    
                         CROSS APPLY STRING_SPLIT(AC.KeyValue, ',') s ) AC    
          ON AC.KeyValue = SM.SurveyMasterId      
        --INNER JOIN CandidateRepliedWith CRW inner join SurveyQuestionAction SQA       
            -- ON SQA.SurveyQuestionID = CRW.SurveyQuestionID      
       left join SurveySelectionTxn sst with(nolock) on sst.Surveyresponseid = sr.SurveyResponseId 
	    LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT WITH(NOLOCK)      
          ON CSCMT.CandidateSurveyTxnID = CST.CandidateSurveyTxnID  
       INNER JOIN Selection AS S WITH (NOLOCK) ON S.CandidateID = sr.MemberId and sst.SelectionID = S.SelectionID              
       INNER JOIN MultipleSelection MS WITH(NOLOCK)ON MS.SelectionID = S.SelectionID  
       INNER JOIN RequirementMaster AS RMm WITH(NOLOCK)  ON RMm.RequirementID = S.RequirementID  
       INNER JOIN CandidateMaster AS CM WITH(NOLOCK)  ON CM.CandidateID = sr.MemberId       
       INNER JOIN RequirementUserTxn AS RUT WITH(NOLOCK) ON RUT.RequirementID = RMm.RequirementID  
       INNER JOIN UserMaster AS UAM WITH(NOLOCK) ON UAM.UserID = RUT.AccountManager      
       INNER JOIN OfferAcceptedTXN AS OATxn WITH(NOLOCK) ON MS.MultipleSelectionID = OATxn.MultipleSelectionID  
       INNER JOIN EmploymentOfferAcceptedTXN AS EOATxn WITH(NOLOCK) ON OATxn.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
       INNER JOIN Employment AS E WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = E.EmploymentOATXNID  
       Left JOIN ClientHolding CHh WITH (NOLOCK) ON CHh.ClientID = RMm.ClientID     
	   
       LEFT JOIN RCCaseMaster RCM with(nolock) ON  RCM.CaseMasterID = CSCMT.CaseMasterID      
          LEFT JOIN UserMaster UM with(nolock) ON UM.UserID= CSCMT.UserID--RCM.RCTeamMemberID       
       LEFT JOIN RequirementMaster AS RM WITH(NOLOCK) ON S.RequirementID=RM.RequirementID      
         Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID      
       Left JOIN UserMaster RangamCaresUser WITH (NOLOCK) ON CH.RangamCareID= RangamCaresUser.UserID --and RangamCaresUser.IsActive = 1             
       Where S.CompanyID=1 AND AC.KeyText = 'Survey.RangamCaresSurveyAfterOrientation'      
       AND ((@LoggedInRole NOT IN (1,5,6,17) AND CSCMT.UserID IN ( SELECT UserID FROM #tblUserID))      
         or(@LoggedInRole  IN (1,5,6,17) AND 1=1))      
         AND ((@RangamCaresRepID > 0 AND RangamCaresUser.UserID = @RangamCaresRepID) 
		             OR ((@RangamCaresRepID is null or @RangamCaresRepID <= 0) AND 1=1 ))      
         ----AND (CSCMT.UserID = CASE       
         ----  WHEN @RangamCaresRepID > 0      
         ----   THEN @RangamCaresRepID      
         ----  ELSE ISNULL(UM.UserID,RangamCaresUser.UserID)      
         ----  END )      
         ----  AND CSCMT.UserID=ISNULL(UM.UserID,RangamCaresUser.UserID)      
       AND CAST( sr.StartDateUtc AS DATE)       
         BETWEEN  CAST(ISNULL(@StartDate, sr.StartDateUtc) AS DATE)      
           AND CAST(ISNULL(@EndDate, sr.StartDateUtc) AS DATE)      
          AND (UM.UserID IS NOT NULL OR RangamCaresUser.UserID IS NOT NULL )       
       Group By sr.SurveyResponseId, UM.UserID,sr.MemberId)
	   ) X
)    
        
----------------------------------End---------------------------------      
      
           
             ---- DECLARE @USERID INT = 0, @StartDate Datetime = '2017-03-01', @EndDate Datetime = '2017-03-29'      
             DECLARE @S VARCHAR(MAX)= '', @listStr VARCHAR(MAX)= '', @listStrCol VARCHAR(MAX)= '';      
             IF OBJECT_ID('tempdb..#T') IS NOT NULL      
                 BEGIN      
                     DROP TABLE #T;      
                 END;      
      
  CREATE TABLE #T(UserID INT,      
  DisplayUserName Varchar(200),      
  QuestionText varchar(500),      
  SurveyAnswer varchar(MAX),      
  SurveyQuestionMasterID INT,      
  Questions Varchar(MAX),      
  SurveyAction varchar(200),       
  ANSCOUNT INT,      
  TotalUserWiseAnswer INT)      
    
 IF(@ActionTaken<=10)      
 BEGIN      
    
            ; WITH T      
                  AS (SELECT DISTINCT         
                             sr.surveyResponseid,      
                             UM.UserID,      
                             UM.DisplayUserName,      
                             SQm.SurveyQuestionMasterID,      
                             SQm.QuestionText AS QuestionText,      
                             CASE      
                                 WHEN sam.AnswerText LIKE '%No%'      
                                 THEN 'No'      
                                 ELSE 'Yes'      
                              END AS SurveyAnswer,      
                             --CRW.SurveyOfferedAnswerID      
                             sam.AnswerText,      
                             sam.CreatedBy,      
                             ActionID = (select ActionID FROM ActionMaster WITH (NOLOCK) WHERE ActionID = @ActionTaken),      
                             SurveyAction =  (select ActionName FROM ActionMaster WITH (NOLOCK) WHERE ActionID = @ActionTaken),      
                      sr.StartDateutc AS SurveyDate      
      
                    FROM dbo.SurveyResponse AS sr WITH (NOLOCK)      
       inner join SurveyResponseTxn srt WITH (NOLOCK) on sr.SurveyResponseId = srt.SurveyResponseId      
       left join CandidateSurveyTxn cst WITH (NOLOCK) on cst.SurveyResponseId = sr.SurveyResponseId      
       left join CandidateSurveyCaseMasterTxn cscmt WITH (NOLOCK) on cscmt.CandidateSurveyTxnID = cst.CandidateSurveyTxnID      
       left JOIN dbo.UserMaster AS um WITH (NOLOCK) ON cscmt.UserID = UM.UserID      
       INNER JOIN dbo.SurveyQuestionMaster AS SQm WITH (NOLOCK) ON sqm.SurveyQuestionMasterID = Srt.SurveyQuestionMasterID      
        INNER JOIN dbo.SurveyAnswerMaster AS sam WITH (NOLOCK) ON  srt.SurveyQuestionMasterID = sam.SurveyQuestionMasterID      
                      AND srt.SurveyAnswerMasterId = sam.SurveyAnswerMasterId      
                           --INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH (NOLOCK) ON SQA.SurveyQuestionID = SQ.SurveyQuestionID      
                      --     INNER JOIN DBO.ActionMaster AS AM WITH (NOLOCK) ON AM.ActionID = SQA.ActionID      
        INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)  ON  SST.SurveyResponseId = SR.SurveyResponseId      
        INNER JOIN Selection S WITH(NOLOCK)       
            ON  S.SelectionID = SST.SelectionID      
        WHERE  S.CompanyID=@CompanyID AND    
      ((@LoggedInRole NOT IN(1,5,6,17) AND UM.UserID IN(SELECT tbl.UserID FROM #tblUserID tbl))      
         or(@LoggedInRole  IN(1,5,6,17) AND 1=1))      
         --AND ((@UserID > 0 AND CSCMT.UserID = @UserID) OR ((@UserID is null or @UserID <= 0) AND 1=1 ))      
         AND UM.UserID = CASE       
           WHEN @UserID > 0      
            THEN @UserID      
           ELSE UM.UserID      
           END       
                        AND CAST(sr.StartDateUtc AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)      
      AND ((@ActionTaken = 0 AND 1 = 1)      
                                OR (@ActionTaken > 0 AND    
        @SurveyMasterID IS NOT NULL     
        AND sr.SurveyMasterID IN (SELECT value FROM STRING_SPLIT(@SurveyMasterID, ',')) ))      
        )      
        INSERT INTO #T      
                  SELECT UserID,      
                         DisplayUserName,      
                         QuestionText,      
                         SurveyAnswer,      
       SurveyQuestionMasterId,      
                         ('Q'+LTRIM(STR(SurveyQuestionMasterID))+''+SurveyAnswer) Questions,      
                         SurveyAction,      
                         COUNT(1) ANSCOUNT,      
                         SUM(COUNT(1)) OVER(PARTITION BY surveyanswer,      
                                                         DisplayUserName,      
                                                         ActionID ORDER BY surveyanswer,      
                                                   DisplayUserName,      
                                                                           ActionID) TotalUserWiseAnswer      
                        
                  FROM T      
        --WHERE T.UserID in (SELECT uSERiD FROM @TempUserList )      
                  GROUP BY UserID,      
                           DisplayUserName,      
                           QuestionText,      
                           SurveyAnswer,      
                           SurveyQuestionMasterId,      
                           SurveyAction,      
                           ActionID      
                  ORDER BY DisplayUserName,      
                   ActionID,      
                           QuestionText,      
                           SurveyAnswer;      
 END      
 IF(@ActionTaken = 15)      
 BEGIN      
  ;WITH T as (SELECT DISTINCT sr.SurveyResponseID,      
                             UserID = CASE WHEN UM.UserID = 55 THEN ISNULL(RangamCaresUser.UserID,UM.UserID)      
           ELSE ISNULL(UM.UserID,RangamCaresUser.UserID) END,      
                             DisplayUserName= CASE WHEN UM.UserID = 55 THEN ISNULL(RangamCaresUser.DisplayUserName, UM.DisplayUserName)      
             ELSE ISNULL(UM.DisplayUserName,RangamCaresUser.DisplayUserName) END,      
                             SQM.SurveyQuestionMasterID,      
                             SQM.QuestionText AS QuestionText,      
                             CASE      
                                 WHEN SAM.AnswerText LIKE '%No%'      
                                 THEN 'No'      
                                 ELSE 'Yes'      
                             END AS SurveyAnswer,      
                             --CRW.SurveyOfferedAnswerID      
                             SAM.AnswerText,      
                             SAM.CreatedBy,      
                             ActionID = (select ActionID FROM ActionMaster WITH (NOLOCK) WHERE ActionID = @ActionTaken),      
        SurveyAction = --CASE WHEN @ActionTaken = 13 THEN 'Rangam Cares'      
            CASE WHEN @ActionTaken = 15 THEN 'Rangam Cares After Orientation'       
            END ,      
                             sr.StartDateUTC AS SurveyDate      
      
     FROM SurveyResponse sr with(nolock)      
      INNER JOIN SurveyResponseTxn srt with(nolock) on srt.SurveyResponseId = sr.SurveyResponseId      
       left join CandidateSurveyTxn cst WITH (NOLOCK) on cst.SurveyResponseId = sr.SurveyResponseId      
       left join CandidateSurveyCaseMasterTxn cscmt WITH (NOLOCK) on cscmt.CandidateSurveyTxnID = cst.CandidateSurveyTxnID      
    INNER JOIN dbo.SurveyQuestionmaster AS SQM WITH(NOLOCK)ON srt.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID       
    INNER JOIN dbo.SurveyAnswerMaster AS SAM WITH(NOLOCK) ON SAM.SurveyAnswerMasterId = srt.SurveyAnswerMasterId       
                 AND srt.SurveyQuestionMasterID = SAM.SurveyQuestionMasterID      
    --INNER JOIN [dbo].[SurveyQuestionAction] AS SQA WITH(NOLOCK) ON SQA.SurveyQuestionID = SQ.SurveyQuestionID      
    left join SurveySelectionTxn sst with(nolock) on sst.Surveyresponseid = sr.SurveyResponseId       
    INNER JOIN Selection AS S WITH (NOLOCK) ON S.CandidateID = sr.MemberId and sst.SelectionID = S.SelectionID              
    INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID      
    INNER JOIN RequirementMaster AS RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID      
    INNER JOIN CandidateMaster AS CM WITH(NOLOCK) ON CM.CandidateID = sr.MemberId      
    INNER JOIN OfferAcceptedTXN AS OATxn WITH(NOLOCK) ON MS.MultipleSelectionID = OATxn.MultipleSelectionID      
    LEFT JOIN EmploymentOfferAcceptedTXN AS EOATxn WITH(NOLOCK) ON OATxn.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID      
    LEFT JOIN Employment AS E WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = E.EmploymentOATXNID      
    LEFT JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID      
    LEFT JOIN UserMaster RangamCaresUser WITH (NOLOCK) ON CH.RangamCareID= RangamCaresUser.UserID  -- AND   RangamCaresUser.IsActive = 1  
    LEFT JOIN RCCaseMaster RCC WITH(NOLOCK) ON cscmt.CaseMasterID=RCC.CaseMasterID      
    LEFT JOIN dbo.UserMaster AS um WITH (NOLOCK) ON cscmt.UserID = UM.UserID --AND um.IsActive = 1     
    WHERE  S.CompanyID=@CompanyID AND     
      ((@LoggedInRole NOT IN (1,5,6,17) AND cscmt.UserID IN (SELECT UserID FROM #tblUserID))      
         or(@LoggedInRole  IN(1,5,6,17) AND 1=1))      
         AND( ((@RangamCaresRepID > 0 AND UM.UserID = @RangamCaresRepID) OR ((@RangamCaresRepID is null or @RangamCaresRepID <= 0) AND 1=1 ))      
         --(UM.UserID = CASE       
         --  WHEN @RangamCaresRepID > 0      
         --   THEN @RangamCaresRepID      
         --  ELSE UM.UserID      
         --  END )      
      
           OR       
           ((@RangamCaresRepID > 0 AND RangamCaresUser.UserID = @RangamCaresRepID) OR ((@RangamCaresRepID is null or @RangamCaresRepID <= 0) AND 1=1 ))      
           --(RangamCaresUser.UserID = CASE       
           --WHEN @RangamCaresRepID > 0      
           -- THEN @RangamCaresRepID      
           --ELSE RangamCaresUser.UserID      
           --END ))      
           )      
      -- AND cscmt.UserID=ISNULL(UM.UserID,RangamCaresUser.UserID)      
      AND       
        CAST(sr.StartDateUTC AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)      
      AND ((@ActionTaken = 0 AND 1 = 1)      
OR (@ActionTaken > 0 AND  @SurveyMasterID IS NOT NULL AND sr.SurveyMasterID IN (SELECT value FROM STRING_SPLIT(@SurveyMasterID, ','))  ))      
         AND (UM.UserID IS NOT NULL OR RangamCaresUser.UserID IS NOT NULL )       
        )      
         INSERT INTO #T      
                  SELECT UserID,      
                         DisplayUserName,      
                         QuestionText,      
                         SurveyAnswer,      
       SurveyQuestionMasterId,      
                         ('Q'+LTRIM(STR(SurveyQuestionMasterId))+''+SurveyAnswer) Questions,      
                         SurveyAction,      
                         COUNT(1) ANSCOUNT,      
                         SUM(COUNT(1)) OVER(PARTITION BY surveyanswer,      
                                                         DisplayUserName,      
         ActionID ORDER BY surveyanswer,      
            DisplayUserName,      
                                                                           ActionID) TotalUserWiseAnswer      
                    
      FROM T      
        --WHERE T.UserID in (SELECT uSERiD FROM @TempUserList )      
                  GROUP BY UserID,      
                            DisplayUserName,      
                            QuestionText,      
                            SurveyAnswer,      
                           SurveyQuestionMasterID,      
                           SurveyAction,      
                           ActionID      
                  ORDER BY DisplayUserName,      
                           ActionID,      
                           QuestionText,      
                           SurveyAnswer;      
 END       
   IF(@PageSize = 0)      
                 BEGIN      
                     SELECT @PageSize = COUNT(0)      
                     FROM #T;      
                 END;                   
             SET @firstRecord = (@pageNo - 1) * @pageSize;   
    IF EXISTS(SELECT 1 from #T)      
    BEGIN         
     SELECT @listStrCol = @listStrCol+'ISNULL(['+Questions+'],0) as ['+Questions+'],'      
        FROM      
        (      
        SELECT DISTINCT      
       Questions      
        FROM #T      
        ) A;      
        SELECT @listStr = @listStr+'['+Questions+'],'      
        FROM      
        (      
        SELECT DISTINCT      
       Questions      
        FROM #T      
        ) A;      
        SELECT @listStrCol = LEFT(@listStrCol, LEN(@listStrCol) - 1);      
        SELECT @listStr = LEFT(@listStr, LEN(@listStr) - 1);      
        SELECT @S = 'SELECT SurveyAction, UserID, DisplayUserName, '+@listStrCol+', Count(1) over() as TotalCount      
          FROM (      
            SELECT UserID, DisplayUserName, Questions,  SurveyAction, ANSCOUNT FROM #T      
           )AS E PIVOT      
           (      
            MIN(ANSCOUNT) for Questions in ( '+@listStr+')      
           )      
           AS EE ORDER BY DisplayUserName OFFSET '+LTRIM(STR(@firstRecord))+'ROWS FETCH  NEXT '+LTRIM(STR(@pageSize))+'ROWS ONLY OPTION (RECOMPILE)';      
        --PRINT(@S);      
        EXEC (@S);      
      
      --get list of users      
     select Distinct SurveyAction, UserId,DisplayUserName FROM #T      
     --select * from #T      
     --get list of Questions      
     select distinct sqm.SurveyQuestionMasterID,QuestionText from SurveyQuestionMaster sqm with(nolock)      
     inner join SurveySectionMaster ssm with(nolock) on ssm.SurveySectionMasterId = sqm.SurveySectionMasterId      
     inner join SurveyAnswerMaster sam with(nolock) on sam.SurveyQuestionMasterId = sqm.SurveyQuestionMasterId      
     where ssm.SurveyMasterId IN (SELECT value FROM STRING_SPLIT(@SurveyMasterID, ','))     
  AND Sqm.IsActive=1      
      
     select UserID, SurveyQuestionMasterID, SurveyAnswer, ANSCOUNT  from #T order by UserID, SurveyQuestionMasterID      
      
       
    
        
   END      
      
         END TRY      
         BEGIN CATCH      
             EXEC dbo.Usperrorhandling;      
         END CATCH;      
     END;

GO


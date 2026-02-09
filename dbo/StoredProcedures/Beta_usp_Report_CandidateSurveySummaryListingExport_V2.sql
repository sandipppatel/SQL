  
  
CREATE PROCEDURE[dbo].[Beta_usp_Report_CandidateSurveySummaryListingExport_V2]  
-- =============================================  
-- Author  : Ravisha Joshi  
-- Create date : 12-Feb-2024  
-- Description : Get summary of candidate completed survey in export to excel file.   
-- Parameters : Exec [Beta_usp_Report_CandidateSurveySummaryListingExport_V2]  0,'2017-01-01','2022-06-30',0,2374,1,1337  
-- =============================================  
/*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.      UpdatedDate              UpdatedBy                  Description
1.         01-Aug-2025           	Brajesh                    Add company to get users
----------------------------------------------------------------------------------------------------
*/
@UserID    INT=0  
,@StartDate DATETIME=NULL  
,@EndDate   DATETIME=NULL  
,@Flag    INT=0  
,@LoginID INT=0  
,@CompanyID TINYINT=0  
,@RangamCaresRepID INT=0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
               
            DECLARE  @ActionTaken INT= 0;  
    SET @ActionTaken = 0;   
                  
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
  
     DECLARE @TempUserList TABLE(uSERiD INT)  
       
      
    IF OBJECT_ID('TEMPDB..#T')IS NOT NULL  
    BEGIN  
      DROP TABLE #T  
    END   
  
      IF OBJECT_ID('TEMPDB..#tblUserID')IS NOT NULL  
    BEGIN  
      DROP TABLE #tblUserID  
    END   
    DECLARE @LoggedInRole INT=0  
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
       JOIN UserReporting ON m.ParentUserID = UserReporting.UserID  
      )  
      INSERT INTO #tblUserID  
      Select UserID,RoleID FROM  
      (SELECT UR.UserID,um.RoleID  
       FROM UserReporting UR WITH (NOLOCK)   
       inner join UserMaster UM ON um.UserID=UR.UserID  
      UNION   
       select @LoginID,@LoggedInRole)m  
    END  
   ELSE IF @LoggedInRole NOT IN(1,5,6,17)  
    BEGIN  
     INSERT INTO #tblUserID  
     SELECT um.UserID,um.RoleID  
      FROM UserMaster UM WITH (NOLOCK) WHERE um.UserID=@UserID  
    END  
  
    
  
   -- SELECT * FROM @TempUserList   
     
       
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
  
             ;WITH T  
                  AS (SELECT DISTINCT  
        sr.SurveyResponseId,  
                             UM.UserID,  
                             UM.DisplayUserName,  
        SQm.SurveyQuestionMasterID,  
                             SQm.QuestionText AS QuestionText,  
                             CASE  
                                 WHEN sam.AnswerText LIKE '%No%'  
                                 THEN 'No'  
                                 ELSE 'Yes'  
                             END AS SurveyAnswer,  
                             sam.AnswerText,  
                             sam.CreatedBy,  
                            SurveyAction = CASE WHEN AC.KeyText = 'Survey.Submission' THEN 'Submission'  
            WHEN AC.KeyText = 'Survey.Interview' THEN 'Interview'  
            WHEN AC.KeyText = 'Survey.OfferAccepted' THEN 'Hired'  
            ELSE NULL  
          END,  
                            sr.StartDateUtc AS SurveyDate  
                      FROM dbo.SurveyResponse AS sr WITH (NOLOCK)  
       INNER JOIN SurveyMaster sm WITH(NOLOCK)  
        ON sm.SurveyMasterId = sr.SurveyMasterID  
       inner join SurveyResponseTxn srt WITH (NOLOCK) on sr.SurveyResponseId = srt.SurveyResponseId  
       left join CandidateSurveyTxn cst WITH (NOLOCK) on cst.SurveyResponseId = sr.SurveyResponseId  
       left join CandidateSurveyCaseMasterTxn cscmt WITH (NOLOCK) on cscmt.CandidateSurveyTxnID = cst.CandidateSurveyTxnID  
                           INNER JOIN dbo.UserMaster AS um WITH (NOLOCK) ON cscmt.UserID = UM.UserID  
          INNER JOIN dbo.SurveyQuestionMaster AS SQm WITH (NOLOCK) ON sqm.SurveyQuestionMasterID = Srt.SurveyQuestionMasterID  
                           INNER JOIN dbo.SurveyAnswerMaster AS sam WITH (NOLOCK) ON  srt.SurveyQuestionMasterID = sam.SurveyQuestionMasterID  
                      AND srt.SurveyAnswerMasterId = sam.SurveyAnswerMasterId                           
          INNER JOIN SurveySelectionTxn SST WITH(NOLOCK)   
            ON  SST.SurveyResponseId = SR.SurveyResponseId  
        INNER JOIN Selection S WITH(NOLOCK)   
            ON  S.SelectionID = SST.SelectionID  
       inner JOIN AppConfig AC WITH(NOLOCK)  
          ON AC.KeyValue = CAST(SR.SurveyMasterID AS VARCHAR(10))   
          AND AC.Keytext in ('Survey.Submission','Survey.Interview','Survey.OfferAccepted')  
                      WHERE S.CompanyID=@CompanyID AND  
        ((@LoggedInRole NOT IN(1,5,6,17) AND cscmt.UserID IN( SELECT UserID FROM #tblUserID ))  
         or(@LoggedInRole  IN(1,5,6,17) AND 1=1))  
         AND cscmt.UserID = CASE   
           WHEN @UserID > 0  
            THEN @UserID  
           ELSE cscmt.UserID  
           END  
                          AND CAST(sr.StartDateUtc AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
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
                                                         DisplayUserName  
                ORDER BY surveyanswer,  
                                                                   DisplayUserName) TotalUserWiseAnswer  
                    
                  FROM T  
                  GROUP BY UserID,  
                           DisplayUserName,  
                           QuestionText,  
                           SurveyAnswer,  
                           SurveyQuestionMasterId,  
                           SurveyAction  
                  ORDER BY DisplayUserName,  
                           QuestionText,  
                           SurveyAnswer;  
  
  
       ;WITH W  
                  AS (SELECT DISTINCT sr.SurveyResponseID,  
                            UserID= CASE WHEN UM.UserID = 55 THEN ISNULL(RangamCaresUser.UserID,UM.UserID)  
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
                             SurveyAction = CASE WHEN AC.KeyText = 'Survey.RangamCaresSurvey' THEN 'RangamCares'  
            WHEN AC.KeyText = 'Survey.RangamCaresSurveyAfterOrientation' THEN 'RangamCaresAfterOrientation'   
            END ,  
                          sr.StartDateUTC AS SurveyDate  
                      FROM SurveyResponse sr with(nolock)  
      INNER JOIN SurveyResponseTxn srt with(nolock) on srt.SurveyResponseId = sr.SurveyResponseId  
       left join CandidateSurveyTxn cst WITH (NOLOCK) on cst.SurveyResponseId = sr.SurveyResponseId  
       left join CandidateSurveyCaseMasterTxn cscmt WITH (NOLOCK) on cscmt.CandidateSurveyTxnID = cst.CandidateSurveyTxnID  
    INNER JOIN dbo.SurveyQuestionmaster AS SQM WITH(NOLOCK)ON srt.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID   
    INNER JOIN dbo.SurveyAnswerMaster AS SAM WITH(NOLOCK) ON SAM.SurveyAnswerMasterId = srt.SurveyAnswerMasterId   
                 AND srt.SurveyQuestionMasterID = SAM.SurveyQuestionMasterID  
    left join SurveySelectionTxn sst with(nolock) on sst.Surveyresponseid = sr.SurveyResponseId   
    LEFT JOIN Selection AS S WITH (NOLOCK) ON S.CandidateID = sr.MemberId and sst.SelectionID = S.SelectionID          
    INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID  
    INNER JOIN RequirementMaster AS RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID  
    INNER JOIN CandidateMaster AS CM WITH(NOLOCK) ON CM.CandidateID = SR.MemberId  
    INNER JOIN OfferAcceptedTXN AS OATxn WITH(NOLOCK) ON MS.MultipleSelectionID = OATxn.MultipleSelectionID  
    INNER JOIN EmploymentOfferAcceptedTXN AS EOATxn WITH(NOLOCK) ON OATxn.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
    Left JOIN Employment AS E WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = E.EmploymentOATXNID  
    Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID  
       Left JOIN UserMaster RangamCaresUser WITH (NOLOCK) ON CH.RangamCareID= RangamCaresUser.UserID  
         LEFT JOIN RCCaseMaster RCC WITH(NOLOCK) ON cscmt.CaseMasterID=RCC.CaseMasterID  
        LEFT JOIN dbo.UserMaster AS um WITH (NOLOCK) ON cscmt.UserID = UM.UserID  
           inner JOIN AppConfig AC WITH(NOLOCK)  
          ON AC.KeyValue = CAST(SR.SurveyMasterID AS VARCHAR(10))   
          AND AC.Keytext in ('Survey.RangamCaresSurveyAfterOrientation')  
                      WHERE S.CompanyID=@CompanyID AND  
       ((@LoggedInRole NOT IN(1,5,6,17) AND cscmt.UserID IN(SELECT UserID FROM #tblUserID))  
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
       --AND cscmt.UserID=ISNULL(UM.UserID,RangamCaresUser.UserID)  
      AND   
                         CAST(sr.StartDateUTC AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)  
       --AND SQA.ActionID = 15)        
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
                                                         DisplayUserName  
                ORDER BY surveyanswer,  
                                                                   DisplayUserName) TotalUserWiseAnswer  
                    
                  FROM W  
GROUP BY UserID,  
                           DisplayUserName,  
                           QuestionText,  
                           SurveyAnswer,  
                           SurveyQuestionMasterId,  
                           SurveyAction  
                  ORDER BY DisplayUserName,  
                           QuestionText,  
                           SurveyAnswer;  
  
    
     select Distinct SurveyAction, UserID,DisplayUserName FROM #T  
  
       select distinct sqm.SurveyQuestionMasterID,QuestionText,  ActionName = CASE WHEN AC.KeyText = 'Survey.Submission' THEN 'Submission'  
            WHEN AC.KeyText = 'Survey.Interview' THEN 'Interview'  
            WHEN AC.KeyText = 'Survey.OfferAccepted' THEN 'Hired'  
            WHEN AC.KeyText = 'Survey.RangamCaresSurvey' THEN 'RangamCares'  
            WHEN AC.KeyText = 'Survey.RangamCaresSurveyAfterOrientation' THEN 'RangamCaresAfterOrientation'  
            ELSE NULL  
          END  
      from SurveyQuestionMaster sqm with(nolock)  
     inner join SurveySectionMaster ssm with(nolock) on ssm.SurveySectionMasterId = sqm.SurveySectionMasterId  
     inner join SurveyAnswerMaster sam with(nolock) on sam.SurveyQuestionMasterId = sqm.SurveyQuestionMasterId  
          inner JOIN AppConfig AC WITH(NOLOCK)  
          ON AC.KeyValue = CAST(ssm.SurveyMasterID AS VARCHAR(10))             
     where  AC.Keytext in ('Survey.Submission','Survey.Interview','Survey.OfferAccepted','Survey.RangamCaresSurveyAfterOrientation')  
  
     select UserID, SurveyQuestionMasterID, SurveyAnswer, ANSCOUNT,SurveyAction  from #T order by UserID, SurveyQuestionMasterID  
      IF OBJECT_ID('TEMPDB..#T')IS NOT NULL  
      BEGIN  
        DROP TABLE #T  
      END   
  
  
             SET NOCOUNT OFF;  
  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO


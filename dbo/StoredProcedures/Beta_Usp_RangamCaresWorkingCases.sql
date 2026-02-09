CREATE PROCEDURE [dbo].[Beta_Usp_RangamCaresWorkingCases]  
/*  
 Author  : Shailesh Desai  
 Created date: 11-FEB-2019  
 Description : Get Employee Working Cases(Open/In Process/ Close) Status Case List For Rangam Cares.....  
  Parameters : Exec [Beta_Usp_RangamCaresWorkingCases] 3,0,1,1341  
 --EmailSentypeID = 12 -- RangamCaresSurvey  
*/  
 --Declare  
  @FilterBy  INT  = 0    -- 1 = Cases Status Without Closed , 2 = Cases Status Only Closed  
 ,@UserId  INT  = 0   
 ,@CompanyID  TINYINT = 0   
 ,@LoginUserID INT=0   
AS         
BEGIN            
 BEGIN TRY  
 SET NOCOUNT ON;   
   
 DECLARE @Inhouse INT =0  
 DECLARE @InHouseClientID INT=110  
    
 SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)   
  inner join UserPermission UM WITH(NOLOCK)  
   ON UM.PermissionID=P.PermissionID   
 WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LoginUserID  
  
   
 IF @FilterBy = 1  -----(1 = Cases Status Without Closed)  
  BEGIN  
   ;With Cases as (  
    SELECT      Row_number() OVER(Partition By rcd.casemasterid Order by RCD.CasDetailid ) Rno,  
     CC.FirstName,  
     CC.LastName,  
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,  
     Birthdate = FORMAT(CC.Birthdate,'MM/dd'),  
     CC.CandidateID,  
     RM.RequirementID,  
     CM.ClientName,  
     RM.RequirementCode,  
     JTM.JobTitleText,  
     OAM.CreatedDate OAMCDate,  
     OAM.ModifiedDate OAMMDate,  
     e.EmploymentStartDate,  
     enddate.EmploymentEndDate AS OfferAcceptedEndDate,  
     OAM.OfferAcceptedStartDate,  
     --RCD.Comments,  
     --RCD.CaseStatusID,  
     RCM.CurrentCaseStatusID AS CaseStatusID,  
     RSM.CaseStatusName,  
     RCM.CaseMasterID,  
     RCM.EmploymentOATXNID,  
     UM.DisplayUserName,  
     OAM.BillRateFromClient,  
     OAM.PayRateToCandidate,  
     Count(1)Over() as TotalCount,  
     Comments = (SELECT STUFF((SELECT '--> Case ' + RSM.CaseStatusName + ' by ' + UM.DisplayUserName + ' on ' + Convert(varchar(20),CAST(RCDD.CreatedDate AS DATE)) + ' : ' + Comments   
        FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE RCDD.CaseMasterID = RCD.CaseMasterID  
        ORDER BY RCDD.CasDetailID ASC  
        FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 0, SPACE(0))),  
  
     --CaseOpenDate=(SELECT top 1 CAST(RCDD.CreatedDate AS DATE)FROM RCCaseDetail RCDD WITH(NOLOCK)  
     --   INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
     --   INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
     --   INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
     --   WHERE RCDD.CaseMasterID = RCD.CaseMasterID AND RCDD.CaseStatusID=1),  
     CaseOpenDate=caseopen.CreatedDate,--CAST(caseopen.CreatedDate AS DATE),  
     CaseOpenHours=DATEDIFF(hour,caseopen.CreatedDate,GETDATE() ),--CAST(caseopen.CreatedDate AS DATE),  
     CaseCloseDate=(SELECT top 1 CAST(RCDD.CreatedDate AS DATE)FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE RCDD.CaseMasterID = RCD.CaseMasterID AND RCDD.CaseStatusID=5),  
     OnBoardingSurveyAnswerCounts=(SELECT COUNT(1) FROM CandidateRepliedWith CRW  WITH (NOLOCK)  
         LEFT JOIN SurveyQuestion SQ WITH (NOLOCK) ON CRW.SurveyQuestionID=SQ.SurveyQuestionID  
         LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON SQA.SurveyQuestionID=SQ.SurveyQuestionID  
         WHERE SQA.ActionID=13 AND CandidateID=CC.CandidateID),  
  
     EmailToCandidateSentDate=(SELECT TOP 1 EC.EmailSentDate FROM EmailToCandidate EC WITH (NOLOCK)  
     LEFT JOIN RangamCaresSuveryEmailTxn RCT WITH (NOLOCK)  
     ON EC.EmailToCandidateID=RCT.EmailToCandidateID  
     WHERE CaseMasterID=RCM.CaseMasterID AND EC.EmailSentTypeID=12),  
  
     IsSurveyMailSent = (SELECT COUNT(1) FROM RangamCaresSuveryEmailTxn RCT WITH (NOLOCK)   
     WHERE CaseMasterID=RCM.CaseMasterID)  
     ,CaseNumber='RC' + right('0000' + convert(varchar(10), Convert(int,caseopen.CaseMasterID)), 6)  
     ,RM.JobTypeID as JobTypeID  
     ,caseopen.CaseMasterID as CID  
       
     FROM RCCaseDetail RCD WITH(NOLOCK)  
     INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCD.CaseMasterID AND RCM.CurrentCaseStatusID = RCD.CaseStatusID  
     INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCM.CurrentCaseStatusID  
     LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.EmploymentOATXNID = RCM.EmploymentOATXNID  
     INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON EOATXN.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID  
     INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID  
     INNER JOIn MultipleSelection MS WITH(NOLOCK)  on MS.MultipleSelectionID=OAT.MultipleSelectionID  
     INNER JOIN Selection S WITH(NOLOCK)     on S.SelectionID=MS.SelectionID  
     INNER JOIN CandidateMaster CC WITH(NOLOCK)   on CC.CandidateID=S.CandidateID  
     INNER JOIN RequirementMaster RM WITH(NOLOCK)  on RM.RequirementID=S.RequirementID  
     INNER JOIN JobTitleMaster JTM WITH(NOLOCK)   on JTM.JobTitleID=RM.JobTitleID  
     INNER JOIN ClientMaster CM WITH(NOLOCK)    on CM.ClientID=RM.ClientID  
     LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID  
     Left Join UserMaster UM WITH (NOLOCK) on UM.UserID = RCM.RCTeamMemberID  
     LEFT JOIN (  
      SELECT Row_number() over( partition by rcdd.CaseMasterID order by rcdd.CreatedDate desc )rownum,  
      rcdd.CreatedDate,rcdd.CaseMasterID FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE  RCDD.CaseStatusID=1  
        ) caseopen on caseopen.CaseMasterID = RCD.CaseMasterID and caseopen.rownum=1  
     LEFT OUTER JOIN (  
        SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,  
         ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank  
         FROM EmploymentEnd)enddate   
        ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1  
     WHERE RCD.CompanyID=@CompanyID AND RCD.CaseStatusID <> 5   
     AND ((@UserId <> 0 AND RCM.RCTeamMemberID = @UserId) OR (@UserId = 0 AND 1 = 1))  
     AND ((@Inhouse>0 AND 1=1)  
        OR( @Inhouse=0 AND   
        (RM.ClientID<>@InHouseClientID  
        OR (RM.RequirementID IN (  
        (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LoginUserID AND a.IsRequirementAssignedActive=1)  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LoginUserID  
          union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LoginUserID)  
        ))))   
     )  
     Select   
     FirstName ,LastName ,CandidateName ,Birthdate ,CandidateID ,RequirementID ,ClientName ,RequirementCode ,JobTitleText ,OAMCDate ,OAMMDate ,EmploymentStartDate ,OfferAcceptedEndDate ,OfferAcceptedStartDate ,CaseStatusID ,CaseStatusName ,CaseMasterID ,
EmploymentOATXNID ,DisplayUserName ,BillRateFromClient ,PayRateToCandidate ,TotalCount ,Comments ,CaseOpenDate ,CaseOpenHours ,CaseCloseDate ,OnBoardingSurveyAnswerCounts ,EmailToCandidateSentDate ,IsSurveyMailSent ,CaseNumber,JobTypeID  
 from Cases Where Rno = 1  
     ORDER BY CID DESC --,CaseOpenDate DESC  
           
    END  
 ELSE IF @FilterBy = 2  -----(2 = Cases Status Only Closed)  
    BEGIN  
     SELECT DISTINCT CC.FirstName,  
     CC.LastName,  
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,  
     Birthdate = FORMAT(CC.Birthdate,'MM/dd'),  
     CC.CandidateID,  
     RM.RequirementID,  
     CM.ClientName,  
     RM.RequirementCode,  
     JTM.JobTitleText,  
     OAM.CreatedDate OAMCDate,  
     OAM.ModifiedDate OAMMDate,  
     e.EmploymentStartDate,  
     enddate.EmploymentEndDate AS OfferAcceptedEndDate,  
     OAM.OfferAcceptedStartDate,  
     --RCD.Comments,  
     RCM.CurrentCaseStatusID AS CaseStatusID,  
     RSM.CaseStatusName,  
     RCM.CaseMasterID,  
     RCM.EmploymentOATXNID,  
     UM.DisplayUserName,  
     OAM.BillRateFromClient,  
     OAM.PayRateToCandidate,  
     Count(1)Over() as TotalCount,  
     Comments = (SELECT STUFF((SELECT '--> Case ' + RSM.CaseStatusName + ' by ' + UM.DisplayUserName + ' on ' + Convert(varchar(20),CAST(RCDD.CreatedDate AS DATE)) + ' : ' + Comments   
        FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE RCDD.CaseMasterID = RCD.CaseMasterID  
        ORDER BY RCDD.CasDetailID ASC  
        FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 0, SPACE(0))),  
     CaseOpenDate=(SELECT top 1 CAST(RCDD.CreatedDate AS DATE)FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE RCDD.CaseMasterID = RCD.CaseMasterID AND RCDD.CaseStatusID=1),  
  
     CaseCloseDate=(SELECT top 1 CAST(RCDD.CreatedDate AS DATE)FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE RCDD.CaseMasterID = RCD.CaseMasterID AND RCDD.CaseStatusID=5),  
     OnBoardingSurveyAnswerCounts=(SELECT COUNT(1) FROM CandidateRepliedWith CRW  WITH (NOLOCK)  
         LEFT JOIN SurveyQuestion SQ WITH (NOLOCK) ON CRW.SurveyQuestionID=SQ.SurveyQuestionID  
         LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON SQA.SurveyQuestionID=SQ.SurveyQuestionID  
         WHERE SQA.ActionID=13 AND CandidateID=CC.CandidateID),  
  
     EmailToCandidateSentDate=(SELECT TOP 1 EC.EmailSentDate FROM EmailToCandidate EC WITH (NOLOCK)  
     LEFT JOIN RangamCaresSuveryEmailTxn RCT WITH (NOLOCK)  
     ON EC.EmailToCandidateID=RCT.EmailToCandidateID  
     WHERE CaseMasterID=RCM.CaseMasterID AND EC.EmailSentTypeID=12),  
  
     IsSurveyMailSent = (SELECT COUNT(1) FROM RangamCaresSuveryEmailTxn RCT WITH (NOLOCK)   
     WHERE CaseMasterID=RCM.CaseMasterID)  
     ,CaseNumber='RC' + right('0000' + convert(varchar(10), Convert(int,RCD.CasDetailID)), 6)  
     ,RM.JobTypeID as JobTypeID  
     FROM RCCaseDetail RCD WITH(NOLOCK)  
     INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCD.CaseMasterID AND RCM.CurrentCaseStatusID = RCD.CaseStatusID  
     INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCM.CurrentCaseStatusID  
     LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.EmploymentOATXNID = RCM.EmploymentOATXNID  
     INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON EOATXN.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID  
     INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID  
     INNER JOIn MultipleSelection MS WITH(NOLOCK)  on MS.MultipleSelectionID=OAT.MultipleSelectionID  
     INNER JOIN Selection S WITH(NOLOCK)     on S.SelectionID=MS.SelectionID  
     INNER JOIN CandidateMaster CC WITH(NOLOCK)   on CC.CandidateID=S.CandidateID  
     INNER JOIN RequirementMaster RM WITH(NOLOCK)  on RM.RequirementID=S.RequirementID  
     INNER JOIN JobTitleMaster JTM WITH(NOLOCK)   on JTM.JobTitleID=RM.JobTitleID  
     INNER JOIN ClientMaster CM WITH(NOLOCK)    on CM.ClientID=RM.ClientID  
     LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID  
     Left Join UserMaster UM WITH (NOLOCK) on UM.UserID = RCM.RCTeamMemberID  
     LEFT OUTER JOIN (  
        SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,  
         ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank  
         FROM EmploymentEnd)enddate   
        ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1  
     WHERE RCD.CompanyID=@CompanyID AND RCD.CaseStatusID = 5  
     AND ((@UserId <> 0 AND RCM.RCTeamMemberID = @UserId)  
                           OR (@UserId = 0 AND 1 = 1))  
     ORDER BY CaseOpenDate DESC  
    END  
 ELSE IF @FilterBy = 3  -----(3 = All Cases Status)  
    BEGIN  
     SELECT DISTINCT CC.FirstName,  
     CC.LastName,  
     ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,  
     Birthdate = FORMAT(CC.Birthdate,'MM/dd'),  
     CC.CandidateID,  
     RM.RequirementID,  
     CM.ClientName,  
     RM.RequirementCode,  
     JTM.JobTitleText,  
     OAM.CreatedDate OAMCDate,  
     OAM.ModifiedDate OAMMDate,  
     e.EmploymentStartDate,  
     enddate.EmploymentEndDate AS OfferAcceptedEndDate,  
     OAM.OfferAcceptedStartDate,  
     --RCD.Comments,  
     RCM.CurrentCaseStatusID AS CaseStatusID,  
     RSM.CaseStatusName,  
     RCM.CaseMasterID,  
     RCM.EmploymentOATXNID,  
     UM.DisplayUserName,  
     OAM.BillRateFromClient,  
     OAM.PayRateToCandidate,  
     Count(1)Over() as TotalCount,  
     Comments = (SELECT STUFF((SELECT '--> Case ' + RSM.CaseStatusName + ' by ' + UM.DisplayUserName + ' on ' + Convert(varchar(20),CAST(RCDD.CreatedDate AS DATE)) + ' : ' + Comments   
        FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE RCDD.CaseMasterID = RCD.CaseMasterID  
        ORDER BY RCDD.CasDetailID ASC  
        FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 0, SPACE(0))),  
     CaseOpenDate=(SELECT TOP 1 CAST(RCDD.CreatedDate AS DATE)FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE RCDD.CaseMasterID = RCD.CaseMasterID AND RCDD.CaseStatusID=1),  
  
     CaseCloseDate=(SELECT TOP 1 CAST(RCDD.CreatedDate AS DATE)FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE RCDD.CaseMasterID = RCD.CaseMasterID AND RCDD.CaseStatusID=5),  
     OnBoardingSurveyAnswerCounts=(SELECT COUNT(1) FROM CandidateRepliedWith CRW  WITH (NOLOCK)  
         LEFT JOIN SurveyQuestion SQ WITH (NOLOCK) ON CRW.SurveyQuestionID=SQ.SurveyQuestionID  
         LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON SQA.SurveyQuestionID=SQ.SurveyQuestionID  
         WHERE SQA.ActionID=13 AND CandidateID=CC.CandidateID),  
	 CaseNumber='RC' + right('0000' + convert(varchar(10), Convert(int,caseopen.CaseMasterID)), 6),
     EmailToCandidateSentDate=(SELECT TOP 1 EC.EmailSentDate FROM EmailToCandidate EC WITH (NOLOCK)  
     LEFT JOIN RangamCaresSuveryEmailTxn RCT WITH (NOLOCK)  
     ON EC.EmailToCandidateID=RCT.EmailToCandidateID  
     WHERE CaseMasterID=RCM.CaseMasterID AND EC.EmailSentTypeID=12),  
  
     IsSurveyMailSent = (SELECT COUNT(1) FROM RangamCaresSuveryEmailTxn RCT WITH (NOLOCK)   
     WHERE CaseMasterID=RCM.CaseMasterID)  
     ,RM.JobTypeID as JobTypeID  
  
  
     FROM RCCaseDetail RCD WITH(NOLOCK)  
     INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCD.CaseMasterID AND RCM.CurrentCaseStatusID = RCD.CaseStatusID  
     INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCM.CurrentCaseStatusID  
     LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.EmploymentOATXNID = RCM.EmploymentOATXNID  
     INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON EOATXN.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID  
     INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID  
     INNER JOIn MultipleSelection MS WITH(NOLOCK)  on MS.MultipleSelectionID=OAT.MultipleSelectionID  
     INNER JOIN Selection S WITH(NOLOCK)     on S.SelectionID=MS.SelectionID  
     INNER JOIN CandidateMaster CC WITH(NOLOCK)   on CC.CandidateID=S.CandidateID  
     INNER JOIN RequirementMaster RM WITH(NOLOCK)  on RM.RequirementID=S.RequirementID  
     INNER JOIN JobTitleMaster JTM WITH(NOLOCK)   on JTM.JobTitleID=RM.JobTitleID  
     INNER JOIN ClientMaster CM WITH(NOLOCK)    on CM.ClientID=RM.ClientID  
     LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID  
     Left Join UserMaster UM WITH (NOLOCK) on UM.UserID = RCM.RCTeamMemberID  
	 LEFT JOIN (  
      SELECT Row_number() over( partition by rcdd.CaseMasterID order by rcdd.CreatedDate desc )rownum,  
      rcdd.CreatedDate,rcdd.CaseMasterID FROM RCCaseDetail RCDD WITH(NOLOCK)  
        INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy  
        INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID  
        WHERE  RCDD.CaseStatusID=1  
        ) caseopen on caseopen.CaseMasterID = RCD.CaseMasterID and caseopen.rownum=1
     LEFT OUTER JOIN (  
        SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,  
         ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank  
         FROM EmploymentEnd)enddate   
        ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1  
     WHERE RCD.CompanyID=@CompanyID AND ((@UserId <> 0 AND RCM.RCTeamMemberID = @UserId)  
                           OR (@UserId = 0 AND 1 = 1))  
     ORDER BY CaseOpenDate DESC  
    END  
  
  
 SET NOCOUNT OFF;  
 END TRY         
 BEGIN CATCH  
   EXEC uspErrorHandling   
 END CATCH;  
END

GO


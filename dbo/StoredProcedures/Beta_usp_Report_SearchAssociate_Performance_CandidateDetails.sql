CREATE PROCEDURE [Beta_usp_Report_SearchAssociate_Performance_CandidateDetails]   
  
--Author : Shailesh Desai
--Created On: 18-July-2024  
--Decription: Report summsry of SA Performance Candidate details for Submission,Interview,Offers Received and Offer Accepted ...  
--Exec Beta_usp_Report_SearchAssociate_Performance_CandidateDetails 1,0,1,'10/01/2017', '10/30/2017',0,1  
  
--DECLARE
@PageNo INT = 1  
,@PageSize INT = 20  
,@Active BIT = 1  
,@StartDate DATETIME =  NULL  --'2017-01-01'  
,@EndDate DATETIME =  NULL -- '2017-03-31'  
,@UserID INT = 225  
,@RequirementID INT = 41471  
,@CompanyID TINYINT = 1   
,@LogInUserID INT = 1341
,@IsArtie Bit=1  
,@ProgramID INT = 1  
AS  
     BEGIN  
         BEGIN TRY  
     
   DECLARE @Inhouse INT =0  
   DECLARE @InHouseClientID INT=110  
  
    IF @StartDate IS NULL  
        BEGIN  
            SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0);--startdate of current quarter  
        END;  
    IF @EndDate IS NULL  
        BEGIN  
            SET @EndDate = DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0));--enddate of current quarter  
        END;  
    ELSE  
        BEGIN  
            SET @EndDate = DATEADD(DD, 1, @EndDate);  
        END;  
       
   IF(@ProgramID <> 2)  
   BEGIN  
  
   SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)   
   inner join UserPermission UM WITH(NOLOCK)  
    ON UM.PermissionID=P.PermissionID   
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID  
  
  ;With Assessment as (
	SELECT S.SelectionID, S.CandidateID, S.RequirementID, MS.Userid,  CAST(Ms.ActionTakenDate as DATE) ActionTakenDate,SS.ActionID
	 FROM MultipleSelection AS MS WITH (NOLOCK)
					INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID				
					WHERE MS.ActionTaken = 1 
						AND MS.Userid = @UserID 
						--AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE)
						AND S.RequirementID = @RequirementID						
)

  SELECT isnull(cm.FirstName, '') + ' ' + isnull(cm.LastName, '') AS CandidateName
		,cm.CandidateID
		,AM.ActionName 
  FROM Assessment Ass WITH (NOLOCK)   
	INNER JOIN MultipleSelection ms WITH (NOLOCK) ON Ass.SelectionID = Ms.SelectionID and ms.ActionTaken = Ass.ActionID 
		  INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = ms.SelectionID
		  INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = ms.SelectionID
          LEFT JOIN SubmissionTXN stxn WITH (NOLOCK)  ON ms.MultipleSelectionID = stxn.MultipleSelectionID   
          LEFT JOIN SubmissionMaster subm WITH (NOLOCK)  ON stxn.SubmissionID = subm.SubmissionID  and subm.SubmissionStatus=2 
		  INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = s.CandidateID
		  Inner Join ActionMaster AM WITH (NOLOCK) ON AM.ActionID = ms.ActionTaken
		  INNER JOIN UserMaster USM WITH(NOLOCK) ON USM.UserID = ms.UserID  
		  INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID  
		  INNER JOIN ClientMaster cmm WITH(NOLOCK) ON cmm.ClientID=RM.ClientID  
        WHERE ss.ActionID IN (3,4,5,6,7)
			and ms.ActionTaken IN (3,4,5,6,7)
      
   END  
   ELSE  
   BEGIN  
  
   SELECT TOP 1 @LogInUserID = UserID From UserMaster WITH (NOLOCK) WHERE UserEmail =   
  (SELECT TOP 1 UserEmail FROM UserMaster WITH (NOLOCK) WHERE UserID = @LogInUserID);  
  
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)   
   inner join UserPermission UM WITH(NOLOCK)  
    ON UM.PermissionID=P.PermissionID   
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID  
    

  ;With Assessment as (
	SELECT S.SelectionID, S.CandidateID, S.RequirementID, MS.Userid,  CAST(Ms.ActionTakenDate as DATE) ActionTakenDate,SS.ActionID
	 FROM MultipleSelection AS MS WITH (NOLOCK)
					INNER JOIN SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID				
					WHERE MS.ActionTaken = 1 
						AND MS.Userid = @UserID 
						--AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE)
						AND S.RequirementID = @RequirementID						
)

  SELECT isnull(cm.FirstName, '') + ' ' + isnull(cm.LastName, '') AS CandidateName
		,cm.CandidateID
		,AM.ActionName 
  FROM Assessment Ass WITH (NOLOCK)   
	INNER JOIN MultipleSelection ms WITH (NOLOCK) ON Ass.SelectionID = Ms.SelectionID  and ms.ActionTaken = Ass.ActionID  
		  INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = ms.SelectionID
		  INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = ms.SelectionID
          LEFT JOIN SubmissionTXN stxn WITH (NOLOCK)  ON ms.MultipleSelectionID = stxn.MultipleSelectionID   
          LEFT JOIN SubmissionMaster subm WITH (NOLOCK)  ON stxn.SubmissionID = subm.SubmissionID  and subm.SubmissionStatus=2 
		  INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = s.CandidateID
		  Inner Join ActionMaster AM WITH (NOLOCK) ON AM.ActionID = ms.ActionTaken
		  INNER JOIN UserMaster USM WITH(NOLOCK) ON USM.UserID = ms.UserID  
		  INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID  
		  INNER JOIN ClientMaster cmm WITH(NOLOCK) ON cmm.ClientID=RM.ClientID  
        WHERE ss.ActionID IN (3,4,5,6,7)
			and ms.ActionTaken IN (3,4,5,6,7)  
   END  
       
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO


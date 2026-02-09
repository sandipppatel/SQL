CREATE PROCEDURE [Beta_usp_Report_SearchAssociate_Performance_Export_CandidateDetails]   
  
--Author : Shailesh Desai  
--Created On: 24-July-2024  
--Decription: export Report summsry candidate details of SA Performance...  
--Exec Beta_usp_Report_SearchAssociate_Performance_Export_CandidateDetails 1,0,1,'10/01/2017', '10/30/2017',0,1  
--DECLARE 
  
@PageNo INT = 1  
,@PageSize INT = 20  
,@Active BIT = 1  
,@StartDate DATETIME = null -- '2021-04-15'  
,@EndDate DATETIME =  null -- '2021-04-16'  
,@UserID INT = 0  
,@CompanyID TINYINT = 1   
,@LogInUserID INT = 0  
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
  
;With ArtiesAssessment as (
	SELECT S.SelectionID
	,(Select Stuff((  
		select ', '+ UM.DisplayUserName 
		from RequirementUserTxn RU with(NOLOCK) 
		INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RU.SDMID   
		Where RU.RequirementID = S.RequirementID  
		for XML PATH('')),1,1,'')) as SDM     
     ,RM.RequirementCode  
     ,cmm.ClientName  
     ,JTM.JobTitleText  
     ,USM.DisplayUserName
	,S.CandidateID
	,S.RequirementID
	,MS.Userid
	,CAST(Ms.ActionTakenDate as DATE) ActionTakenDate
	,ISNULL(cm.FirstName, '') + ' ' + isnull(cm.LastName, '') AS CandidateName
	 FROM MultipleSelection AS MS WITH (NOLOCK)
		INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
		INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID	
		INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
		INNER JOIN UserMaster USM WITH(NOLOCK) ON MS.UserID = USM.UserID
		INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID  
        INNER JOIN ClientMaster cmm WITH(NOLOCK) ON cmm.ClientID=RM.ClientID  
	    INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
	WHERE MS.ActionTaken = 1		
		AND ((@UserID = 0 AND 1 = 1) OR (@UserID > 0 AND MS.UserID = @UserID))
		AND RoleID IN(10,31,32,37)
		AND ((@Active = 1 AND USM.IsActive = 1)  OR (@Active = 0 AND 1 = 1))							
) 
, ReqList as(
Select *
		,Assessment = 1
		,Submission=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN SubmissionTXN stxn WITH (NOLOCK)
											ON ms.MultipleSelectionID = stxn.MultipleSelectionID
										INNER JOIN SubmissionMaster subm WITH (NOLOCK)
											ON stxn.SubmissionID = subm.SubmissionID
										INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ms.SelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = s.SelectionID
								WHERE SS.ActionID = 3 AND subm.SubmissionStatus = 2
									AND S.CandidateID  = A.CandidateID AND S.RequirementID  = A.RequirementID
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE)
								)
		,Shortlisted=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN ShortlistedMaster stxn WITH (NOLOCK)
											ON ms.MultipleSelectionID = stxn.MultipleSelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = ms.SelectionID
								WHERE SS.ActionID = 4
									AND ms.selectionid = A.selectionid
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE)
								)
		,Interview=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
										INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
										INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ms.SelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = s.SelectionID
								WHERE SS.ActionID = 5
									AND S.CandidateID  = A.CandidateID
									AND S.RequirementID  = A.RequirementID
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE))
		,OfferReceived =(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN dbo.OfferReceivedTXN AS ORT WITH (NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
										INNER JOIN dbo.OfferReceivedMaster AS ORM WITH (NOLOCK) ON ORM.OfferReceivedID = ORT.OfferReceivedID										
										INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ms.SelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = s.SelectionID
								WHERE SS.ActionID = 6
									AND S.CandidateID  = A.CandidateID
									AND S.RequirementID  = A.RequirementID
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE))
		,Hires =(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
										INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
										INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ms.SelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = s.SelectionID
								WHERE SS.ActionID = 7
									AND S.CandidateID  = A.CandidateID
									AND S.RequirementID  = A.RequirementID
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE))
		from ArtiesAssessment A WITH(NOLOCK)
		)

		Select * from ReqList
		Where Submission + Shortlisted + Interview + OfferReceived + Hires  > 0   
   END  
   ELSE  
   BEGIN  
  
   SELECT TOP 1 @LogInUserID = UserID From UserMaster WITH (NOLOCK) WHERE UserEmail =   
  (SELECT TOP 1 UserEmail FROM UserMaster WITH (NOLOCK) WHERE UserID = @LogInUserID);  
  
  SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)   
   inner join UserPermission UM WITH(NOLOCK)  
    ON UM.PermissionID=P.PermissionID   
  WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID  
  
  ;With ArtiesAssessment as (
	SELECT S.SelectionID
	,'--' as SDM     
     ,RM.RequirementCode  
     ,cmm.ClientName  
     ,JTM.JobTitleText  
     ,USM.DisplayUserName
	,S.CandidateID
	,S.RequirementID
	,MS.Userid
	,CAST(Ms.ActionTakenDate as DATE) ActionTakenDate
	,ISNULL(cm.FirstName, '') + ' ' + isnull(cm.LastName, '') AS CandidateName
	 FROM MultipleSelection AS MS WITH (NOLOCK)
		INNER JOIN SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
		INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID	
		INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
		INNER JOIN UserMaster USM WITH(NOLOCK) ON MS.UserID = USM.UserID
		INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID  
        INNER JOIN ClientMaster cmm WITH(NOLOCK) ON cmm.ClientID=RM.ClientID  
	    INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
	WHERE MS.ActionTaken = 1		
		AND ((@UserID = 0 AND 1 = 1) OR (@UserID > 0 AND MS.UserID = @UserID))
		AND RoleID IN(10,31,32,37)
		AND ((@Active = 1 AND USM.IsActive = 1)  OR (@Active = 0 AND 1 = 1))							
) 
, ReqList as(
Select *
		,Assessment = 1
		,Submission=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN SubmissionTXN stxn WITH (NOLOCK)
											ON ms.MultipleSelectionID = stxn.MultipleSelectionID
										INNER JOIN SubmissionMaster subm WITH (NOLOCK)
											ON stxn.SubmissionID = subm.SubmissionID
										INNER JOIN Selection s WITH (NOLOCK)
											ON s.SelectionID = ms.SelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK)
											ON SS.SelectionID = s.SelectionID
								WHERE SS.ActionID = 3 AND subm.SubmissionStatus = 2
									AND S.CandidateID  = A.CandidateID AND S.RequirementID  = A.RequirementID
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE)
								)
		,Shortlisted=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN ShortlistedMaster stxn WITH (NOLOCK)
											ON ms.MultipleSelectionID = stxn.MultipleSelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK)
											ON SS.SelectionID = ms.SelectionID
								WHERE SS.ActionID = 4
									AND ms.selectionid = A.selectionid
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE)
								)
		,Interview=(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
										INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
										INNER JOIN Selection s WITH (NOLOCK)
											ON s.SelectionID = ms.SelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK)
											ON SS.SelectionID = s.SelectionID
								WHERE SS.ActionID = 5
									AND S.CandidateID  = A.CandidateID
									AND S.RequirementID  = A.RequirementID
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE))
		,OfferReceived =(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN OfferReceivedTXN AS ORT WITH (NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
										INNER JOIN OfferReceivedMaster AS ORM WITH (NOLOCK) ON ORM.OfferReceivedID = ORT.OfferReceivedID																				
										INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ms.SelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = s.SelectionID
								WHERE SS.ActionID = 6
									AND S.CandidateID  = A.CandidateID
									AND S.RequirementID  = A.RequirementID
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE))		
		,Hires =(SELECT COUNT(1) FROM MultipleSelection ms WITH (NOLOCK)
										INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
										INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
										INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ms.SelectionID
										INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = s.SelectionID
								WHERE SS.ActionID = 7
									AND S.CandidateID  = A.CandidateID
									AND S.RequirementID  = A.RequirementID
									AND CAST(Ms.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as Date) and CAST(@EndDate as DATE))
		from ArtiesAssessment A WITH(NOLOCK)
		)

		Select * from ReqList
		Where Submission + Shortlisted + Interview + OfferReceived + Hires  > 0  
   END  
       
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO


CREATE PROCEDURE [Beta_usp_GetAll_WorkInstructionsDetailsByCandidate] 
--Author		: Sweta Rana
--Created On	: 31-3-2020
--Description	: Get All Work instruction Details
--Parameters	: EXEC  [dbo].[Beta_usp_GetAll_WorkInstructionsDetailsByCandidate] 1,2694
 @CompanyID TINYINT=1
,@EmploymentOATxnID INT=0


AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    

SELECT CM.CandidateName,RM.RequirementCode,client.ClientName,RM.RequirementID,CM.CandidateID,S.SelectionID,
eTXN.EmploymentOATXNID
FROM 
EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)					
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
				ON OAT.OfferAcceptedTXNID=eTXN.OfferAcceptedTXNID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)
				ON  MS.SelectionID=s.SelectionID
			INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)
				ON  CM.CandidateID=S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON  RM.RequirementID=S.RequirementID
			INNER JOIN ClientMaster client WITH(NOLOCK)
				ON client.ClientID=RM.ClientID
			--INNER JOIN CandidateResume CR WITH(NOLOCK)
			--ON CR.CandidateID=CM.CandidateID
			--INNER JOIN ResumeEducation RE WITH(NOLOCK) ON CR.ResumeID=RE.ResumeID
			WHERE eTXN.EmploymentOATXNID=@EmploymentOATxnID
			AND eTXN.CompanyID=@CompanyID
			

SELECT [EmployeeRemoteDetailsID]
      ,[EmploymentOATXNID]
      ,CAST(ERD.IsRemote AS INT) as IsEmployeeffSiteOrOnsite
      ,CAST(RemoteStartDate As Date) as EmployeeOffSiteStartDate
      ,CAST(RemoteEndDate as Date) as  EmployeeOffSiteEndDate
      ,CAST(IsEssential AS INT) as IsEssentialOrNotEssential
      ,CAST(IsRequiredOffSite AS INT) as IsRequiredOnsiteOrOffsite
      ,IsSymptomsVisible as IsSymptomsVisible
      ,CreatedOrModifiedDate  
      ,Um.DisplayUserName as UserName
	 --,Comment = (SELECT STUFF((SELECT '-->'+UM.DisplayUserName + ' on ' + Convert(varchar(20),CAST(ERDC.CreatedDate AS DATE)) + ' : ' + ERDC.Comments  
		--						FROM EmploymentRemoteDetailsComments ERDC WITH(NOLOCK)
		--						--INNER JOIN EmploymentRemoteDetails ED WITH(NOLOCK) ON ERDC.EmploymentRemoteDetailsID=ED.EmployeeRemoteDetailsID
		--						INNER JOIN UserMaster UM WITH(NOLOCK) ON ERDC.CreatedBy=UM.UserID
		--						WHERE ERDC.EmploymentOATXNID=@EmploymentOATxnID
		--						ORDER BY ERDC.EmploymentRemoteDetailsCommentsID DESC
		--						FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 0, SPACE(0)))
	 FROM EmploymentRemoteDetails ERD WITH(NOLOCK)
	 INNER JOIN UserMaster UM WITH(NOLOCK) ON ERD.CreatedBy=UM.UserID
	 WHERE ERD.EmploymentOATXNID=@EmploymentOATxnID
	 AND ERD.CompanyID=@CompanyID

SELECT EmployeeReducedHoursDetailsID
      ,EmploymentOATxnID
      ,ReducedHours as ReducedHours
      ,ReducedHoursStartDate
      ,ReducedHoursEndDate
      ,CreatedOrModifiedDate as ReducedHoursCreatedOrModifiedDate
      ,UM.DisplayUserName as ReducedHoursUserName
  FROM EmploymentReducedHoursDetails ERHD WITH(NOLOCK)
  INNER JOIN UserMaster UM WITH(NOLOCK) ON ERHD.CreatedOrModifiedBy=UM.UserID
	 WHERE ERHD.EmploymentOATXNID=@EmploymentOATxnID
	 AND ERHD.CompanyID=@CompanyID

   SELECT EmploymentLeaveDetailsID
      ,EmploymentOATxnID
      ,LeaveTypeID
      ,StartDate as LeaveStartDate
      ,EndDate as LeaveEndDate
      ,CreatedOrModifiedDate as LeaveCreatedOrModifiedDate
      ,UM.DisplayUserName as LeaveUserName
  FROM EmploymentLeaveDetails ELD WITH(NOLOCK)
  INNER JOIN UserMaster UM WITH(NOLOCK) ON ELD.CreatedBy=UM.UserID
	 WHERE ELD.EmploymentOATXNID=@EmploymentOATxnID
	 AND ELD.CompanyID=@CompanyID

SELECT EmploymentRemoteDetailsCommentsID,ERDC.Comments as Comment,
ERDC.CreatedDate as CommentsCreatedOrModifiedDate,
      UM.DisplayUserName as CommentsUserName
  FROM EmploymentRemoteDetailsComments ERDC WITH(NOLOCK)
  INNER JOIN UserMaster UM WITH(NOLOCK) ON ERDC.CreatedBy=UM.UserID
	 WHERE ERDC.EmploymentOATXNID=@EmploymentOATxnID
	 AND ERDC.CompanyID=@CompanyID
	 Order by ERDC.CreatedDate DESC

  

SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


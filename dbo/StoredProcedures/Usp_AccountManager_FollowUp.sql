CREATE PROCEDURE [Usp_AccountManager_FollowUp]
	/*
Author		: Nehal
Updated On	: 19/08/2015
Description : Retrive the Acount Manager Work details.
Parameteres	: Exec [Usp_AccountManager_FollowUp] 1,50,66,null,null
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@UserID INT = 0
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 10

		IF (@StartDate IS NULL)
		BEGIN
			SET @StartDate = DATEADD(month, - 6, getdate())
		END

		IF (@EndDate IS NULL)
		BEGIN
			SET @EndDate = GETDATE()
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize;

		SELECT E.EmploymentID AS EmploymentID
			,FirstName + ' ' + LastName AS Consultant
			,RequirementCode AS JobCode
			,ClientName AS Client
			,E.PayRate AS PR
			,CASE 
				WHEN OAM.ContractTypeID IN (
						1
						,3
						,4
						) --For W2/W2orCorpToCorp/W2-ExhibitA
					THEN cast(E.PayRate * 1.17 AS DECIMAL(10, 2))
				ELSE cast(E.PayRate AS DECIMAL(10, 2))
				END AS APR
			,E.BillRate AS BR
			,ABR = cast(E.BillRate - (
					E.BillRate * (
						isnull((
								SELECT sum(CASE 
											WHEN CD1.DiscountPercentage > 1
												THEN CD1.DiscountPercentage / 100
											ELSE cd1.DiscountPercentage
											END) AS DiscountPercentage
								FROM ClientDiscount CD1 WITH (NOLOCK)
								WHERE cd1.ClientID = rm.ClientID
								), 0) / 100
						)
					) AS DECIMAL(10, 2))
			,TR = STUFF((
					SELECT ', ' + UM.DisplayUserName
					FROM UserMaster UM WITH (NOLOCK)
					INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON UM.UserID = RAT.UserID
					WHERE UM.IsActive = 1
						AND UM.RoleID = 8 --TR role, if req. assign to any other role, please include that role id
						AND RAT.IsRequirementAssignedActive = 1
						AND RAT.RequirementID = RM.RequirementID
					FOR XML PATH('')
					), 1, 1, '')
			,RD.CreatedDate AS RequisitionDate
			,E.EmploymentStartDate AS OfferStartDate
			,CCT.ClientContactName AS VMSManager
			,HiringMGR = STUFF((
					SELECT ',' + b.ClientHiringManagerName
					FROM RequirementHiringManagerTxn a WITH (NOLOCK)
						,ClientHiringManagerMaster b WITH (NOLOCK)
					WHERE a.RequirementID = RM.RequirementID
						AND a.ClientHiringManagerID = b.ClientHiringManagerID
					FOR XML PATH('')
					), 1, 1, '')
			,CM.CandidateID AS CandidateID
			,RM.RequirementID AS RequirementID
			,EOAT.EmploymentOATXNID AS EOATXNID
			,count(0) over() as TotalCount
		FROM MultipleSelection MS WITH (NOLOCK)
		INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID ---Candidate JOINS---
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID ---START Requirement JOINS---
		INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
		INNER JOIN ClientMaster ClM WITH (NOLOCK) ON RM.ClientID = ClM.ClientID
		INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
		LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
		LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID -------END--------
		INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID ---START Offer Accepted and Employment JOINS---
		INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
		INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
		INNER JOIN Employment E WITH (NOLOCK) ON EOAT.EmploymentOATXNID = E.EmploymentOATXNID -----------------------END----------------------------------
		WHERE  OAM.HiringStatusID <> 3  --------- changed by sandip OAM.HiringStatusID <> 5 -- Hiring Status = Not Hired
			AND MS.ActionTaken = 7 -- Action Taken = Offer Accepted
			AND CONVERT(VARCHAR(6), MS.ActionTakenDate, 12) >= CONVERT(VARCHAR(6), convert(DATE, @StartDate), 12)
			AND CONVERT(VARCHAR(6), MS.ActionTakenDate, 12) <= CONVERT(VARCHAR(6), convert(DATE, @EndDate), 12)
			AND MS.UserID = (case when (@UserID!=0 and @UserID is Not null) then @UserID else Ms.UserID end)
		ORDER BY E.EmploymentID OFFSET @firstRecord Rows

		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


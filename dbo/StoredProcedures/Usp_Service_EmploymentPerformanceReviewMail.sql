


CREATE PROCEDURE [Usp_Service_EmploymentPerformanceReviewMail]
/*
	Author		:	Haresh 
	Update date	:	24-Aug-2015
	Description	:	Get Employment Document Check list details...................
 	Parameters	:	Exec [usp_EmploymentPerformanceReviewMail]
*/
AS
BEGIN
	BEGIN TRY
--		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		-- The # of rows affected ny the different commands
		-- does not interest the application, so turn NOCOUNT ON
		SET NOCOUNT ON

		SELECT S.SelectionID
			,S.RequirementID
			,S.CandidateID
			,Emp.EmploymentID
			,CCT.ClientContactTxnID
			,CCT.ClientContactName
			,CCT.Email AS VendorEmail
			,RM.RequirementCode
			,JTM.JobTitleText
			,CM.FirstName
			,CM.LastName
			,CM.Email AS CandidateEmail
			,Emp.EmploymentStartDate
			,a.EmploymentExpectedEndDate
		FROM Selection S WITH(NOLOCK)
		INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
		INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
		INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
		INNER JOIN ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID
		INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
		INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
		INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
		INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
		INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
		INNER JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID
		LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
		LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
		LEFT OUTER JOIN (
				SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
				RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
				FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1
		WHERE 
		 NOT exists (	
				SELECT 1 FROM VendorMailManage WITH(NOLOCK) where Emp.EmploymentID = VendorMailManage.EmployeeID	
					GROUP BY EmployeeID	HAVING COUNT(1) >= 1
				)
			AND
		 --(convert(VARCHAR(50), EmploymentStartDate, 101)) = (convert(VARCHAR(50), dateadd(month, -6, getdate()), 101))
			--AND 
				
			MS.ActionTaken = 7
			AND OAM.HiringStatusID=2
			AND EmploymentStartDate >= DATEADD(month, - 6, GETDATE())
			AND EmploymentStartDate <= DATEADD(month, - 1, GETDATE())
			AND CCT.Email IS NOT NULL AND  CCT.Email<>''
				AND RM.ClientID<>110
		UNION ALL
		
		SELECT S.SelectionID
			,S.RequirementID
			,S.CandidateID
			,Emp.EmploymentID
			,CCT.ClientContactTxnID
			,CCT.ClientContactName
			,CCT.Email AS VendorEmail
			,RM.RequirementCode
			,JTM.JobTitleText
			,CM.FirstName
			,CM.LastName
			,CM.Email AS CandidateEmail
			,Emp.EmploymentStartDate
			,a.EmploymentExpectedEndDate
		FROM Selection S WITH(NOLOCK)
		INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
		INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
		INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
		INNER JOIN ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID
		INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
		INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
		INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
		INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
		INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
		INNER JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID
		LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
		LEFT OUTER JOIN ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
		LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
				RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
				FROM EmploymentEnd 	
					) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1
		WHERE Emp.EmploymentID NOT IN (
				SELECT EmployeeID
				FROM VendorMailManage
				GROUP BY EmployeeID
				HAVING COUNT(1) >= 2
				)
			AND (convert(VARCHAR(50), EmploymentStartDate, 101)) = (convert(VARCHAR(50), dateadd(month, - 2, getdate()), 101))
			AND MS.ActionTaken = 7
			AND OAM.HiringStatusID=2
			AND EmploymentStartDate >= DATEADD(month, - 6, GETDATE())
			AND EmploymentStartDate <= DATEADD(month, - 1, GETDATE())
			AND CCT.Email IS NOT NULL AND  CCT.Email<>''
				AND RM.ClientID<>110
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


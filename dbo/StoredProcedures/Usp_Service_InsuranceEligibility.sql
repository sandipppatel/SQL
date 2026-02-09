CREATE PROCEDURE [Usp_Service_InsuranceEligibility]
/*
	Author		:	Haresh 
	Update date	:	28-Aug-2014
	Description	:	List of Candidate has Eligible for Insurance ...
					1st NOV - Exclude Talon and Viaquest candidate from the notification
 	Parameters	:	Exec [Usp_Service_InsuranceEligibility]
*/
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		
				SELECT client.ClientName
					,RM.RequirementCode
					,CM.FirstName + ' ' + ISNULL(CM.LastName, '') AS 'CandidateName'
					,emp.EmploymentStartDate 'OfferStartDate'
					,a.EmploymentExpectedEndDate AS 'OfferEndDate'
					,a.EmploymentOATXNID
					,S.SelectionID
					,emp.BillRate
					,emp.PayRate
					,AccountManager = AM.DisplayUserName				
				FROM Selection S WITH(NOLOCK)
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)	ON AM.UserID=RUT.AccountManager
				INNER JOIN ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				left join CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CM.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN MultipleSelection Ms WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID
				INNER JOIN OfferAcceptedTXN oxTxn WITH(NOLOCK) ON oxTxn.MultipleSelectionID = Ms.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oxTxn.OfferAcceptedID
				INNER JOIN EmploymentOfferAcceptedTXN eoTxn WITH(NOLOCK) ON eoTxn.OfferAcceptedTXNID = oxTxn.OfferAcceptedTXNID
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = eoTxn.EmploymentOATXNID  
				INNER JOIN Employment emp WITH(NOLOCK) ON emp.EmploymentOATXNID = eoTxn.EmploymentOATXNID
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = eoTxn.EmploymentOATXNID	AND destrank=1
				WHERE SS.ActionID = 7
					AND Ms.ActionTaken = 7
					AND OAM.HiringStatusID = 2
					and DATEDIFF(Day, emp.EmploymentStartDate, GetDate()) = 50 --We have to change this service effective 1/1/2018 and the reminder should come on 50th day from start date 
					AND a.EmploymentExpectedEndDate >= CONVERT(DATETIME, GETDATE())
					and EPSD.EmploymentProjectStatusMasterID = 1
					AND client.ClientAccountTypeID = 1 ------  ONLY FOR RCI CA
				    -- AND CP.PortalNameID NOT IN (11,12,17) ------  NOT FOR VETERANCE CANDIDATE ( 11 = RCI Veteran, 12 = SourceVets (ViaQuest), 17 = ViaQuest(Payroll))
		--	END
		--END

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


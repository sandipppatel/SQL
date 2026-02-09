
CREATE PROCEDURE  [Usp_Service_ContractCompleted]
/*
Author		 :	Haresh 
Updated ON.	 :	20/08/2015
Description	 :	Candidate Contract Competion 
Parameter		 :	Exec [dbo].[usp_ContractCompleted]
Updated By	 :	Sandip Patel. Due to Some reason Employement project status (EPSD.EmploymentProjectStatusMasterID <> 1) and Employment Expected End Date (DATEDIFF(Day, GetDate(),a.EmploymentExpectedEndDate )>=7 --less then 6 month 
					AND DATEDIFF(Day, GetDate(),a.EmploymentExpectedEndDate )<=30) Condition did not acceptable, It could not return any result. So we need to update Employment Project Status as a CURRENT.
				1st NOV - Exclude Talon and Viaquest candidate from the notification
*/
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		
				SELECT Etxn.EmploymentOATXNID
					,Emp.EmploymentID
					,S.SelectionID
					,S.RequirementID
					,S.CandidateID
					,RM.RequirementCode
					,client.ClientName
					,JTM.JobTitleText
					,LEFT(ISNULL(dbo.udf_StripHTML(Rm.RequirementJobDescription),'--'), 150) + '...' AS JobDescription
					,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
					,Emp.EmploymentStartDate
					,a.EmploymentExpectedEndDate AS 'EmploymentEndDate'
					,isnull(AMuser.UserID, 0) AS AMuserID
				FROM Selection S WITH(NOLOCK)
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				left join CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CM.CandidateID
				INNER JOIN ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID
				LEFT OUTER JOIN UserMaster RCuser WITH(NOLOCK) ON RCuser.UserID = RU.ResourceCoordinator
				LEFT OUTER JOIN UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager
				INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
				Left Join EmploymentProjectStatusDetail EPSD with(NOLOCK) ON EPSD.EmploymentOATXNID	 = Etxn.EmploymentOATXNID
				INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
				INNER JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1
					
				LEFT OUTER JOIN ContractCompletionSendMail CCSM WITH(NOLOCK) ON CCSM.CandidateID = S.CandidateID
					AND CCSM.RequirementID = S.RequirementID
				WHERE CCSM.RequirementID IS NULL
					AND RM.ClientID<>110
					AND MS.ActionTaken = 7
					AND OAM.HiringStatusID = 2
					AND DATEDIFF(Day, GetDate(),a.EmploymentExpectedEndDate )>=7  
					AND DATEDIFF(Day, GetDate(),a.EmploymentExpectedEndDate )<=30
					AND EPSD.EmploymentProjectStatusMasterID IN (1,10,11)
				     AND client.ClientAccountTypeID = 1 ----  ONLY FOR RCI CA
				     AND CP.PortalNameID NOT IN (11,12,17) ------  NOT FOR VETERANCE CANDIDATE ( 11 = RCI Veteran, 12 = SourceVets (ViaQuest), 17 = ViaQuest(Payroll))
				
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

